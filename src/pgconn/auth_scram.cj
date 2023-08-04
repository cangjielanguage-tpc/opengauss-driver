package pgconn

from std import convert.*
from std import io.*
from crypto import crypto.{SecureRandom}
from zuchongzhi import crypto.digests.{SHA256}
from zuchongzhi import kdf.{PBKDF2}
from zuchongzhi import crypto.macs.HMac
from encoding import base64.*
from serialization import serialization.*
from encoding import json.*
import subtle.*

extend PgConn {
    func scramAuth(mechanisms: Array<String>, password: String) {
        let sc = scramClient(mechanisms, password)
        let saslInitResp = SASLInitialResponse("SCRAM-SHA-256", sc.clientFirstMessage())
        send(saslInitResp)
        flush()
        let saslContinue = rxSASLContinue()
        sc.recvContinueMsg(saslContinue.data)
        let saslResponse = SASLResponse(sc.clientFinalMessage().toUtf8Array())
        send(saslResponse)
        flush()
        let saslFinal = rxSASLFinal()
        return sc.recvFinalMsg(saslFinal.data)
    }
    func rxSASLContinue(): AuthenticationSASLContinue {
        let m = receiveMessage()
        logger.debug("pgconn[${objId}] in rxSASLContinue recv ${m}")
        match (m) {
            case Ok(msg) =>
                match (msg) {
                    case bm: AuthenticationSASLContinue => return bm
                    case bm: ErrorResponse => throw SqlException(bm.getMessage())
                    case _ => ()
                }
            case _ => ()
        }
        throw SqlException("expected AuthenticationSASLContinue message but received unexpected message ${m}")
    }
    func rxSASLFinal(): AuthenticationSASLFinal {
        let m = receiveMessage()
        logger.debug("pgconn[${objId}] in rxSASLFinal recv ${m}")
        match (m) {
            case Ok(msg) =>
                match (msg) {
                    case bm: AuthenticationSASLFinal => return bm
                    case bm: ErrorResponse => throw SqlException(bm.getMessage())
                    case _ => ()
                }
            case _ => ()
        }
        throw SqlException("expected AuthenticationSASLFinal message but received unexpected message ${m}")
    }
}

class scramClient <: Serializable<scramClient> {
    let mechanisms: Array<String>
    let password: Array<Byte>
    var clientNonce = Array<Byte>()
    var clientFirstMessageBare = Array<Byte>()
    var serverFirstMessage: Array<Byte> = []
    var clientAndServerNonce: Array<Byte> = []
    var salt: Array<Byte> = []
    var iterations = 0
    var saltedPassword: Array<Byte> = []
    var authMessage: Array<Byte> = []
    init(mechanisms: Array<String>, password: String) {
        this.mechanisms = mechanisms
        this.password = password.toUtf8Array()
        let nonceLen = 16
        let buf = Array<Byte>(nonceLen + encodedLen(nonceLen), item: 0)
        let rand = SecureRandom()
        buf[0..nonceLen] = rand.nextBytes(Int32(nonceLen))
        clientNonce = buf[nonceLen..]
        let b64 = toBase64String(buf[0..nonceLen])
        clientNonce[..] = b64.toUtf8Array()
    }
    func encodedLen(n: Int64): Int64 {
        return (n + 2) / 3 * 4 // minimum # 4-char quanta, 3 bytes each
    }
    func clientFirstMessage(): Array<Byte> {
        let clientNonceStr = "n=,r=${String.fromUtf8(clientNonce)}"
        clientFirstMessageBare = clientNonceStr.toUtf8Array()
        return "n,,${clientNonceStr}".toUtf8Array()
    }
    func clientFinalMessage(): String {
        let clientFinalMessageWithoutProof = "c=biws,r=${String.fromUtf8(clientAndServerNonce)}"
        saltedPassword = PBKDF2.key(password, salt, iterations, 32, SHA256.new)
        let authMsgAL = ArrayList<Byte>(clientFirstMessageBare)
        authMsgAL.append(b',')
        authMsgAL.appendAll(serverFirstMessage)
        authMsgAL.append(b',')
        authMsgAL.appendAll(clientFinalMessageWithoutProof.toUtf8Array())
        authMessage = authMsgAL.toArray()
        let clientProof = computeClientProof(saltedPassword, authMessage)
        return "${clientFinalMessageWithoutProof},p=${String.fromUtf8(clientProof)}"
    }
    func recvContinueMsg(data: Array<Byte>): Unit {
        this.serverFirstMessage = data
        var buf = data
        if (buf[0..2] != b"r=") {
            throw SqlException(
                "invalid SCRAM server-first-message[${toHexString(buf)}] received from server: did not include r=")
        }
        buf = buf[2..]
        if (let Some(idx) = io.indexOf(buf, b',', start: 0)) {
            clientAndServerNonce = buf[0..idx]
            buf = buf[idx + 1..]
        } else {
            return
        }
        if (buf[0..2] != b"s=") {
            throw SqlException(
                "invalid SCRAM server-first-message[${toHexString(buf)}] received from server: did not include s=")
        }
        buf = buf[2..]
        if (let Some(idx) = io.indexOf(buf, b',', start: 0)) {
            let saltStr = buf[0..idx]
            buf = buf[idx + 1..]
            salt = base64.fromBase64String(String.fromUtf8(saltStr)) ?? []
        } else {
            return
        }
        if (buf[0..2] != b"i=") {
            throw SqlException(
                "invalid SCRAM server-first-message[${toHexString(buf)}] received from server: did not include i=")
        }
        buf = buf[2..]
        let iterationsStr = buf
        match (Int64.tryParse(String.fromUtf8(iterationsStr))) {
            case None => throw SqlException("invalid SCRAM iteration count received from server")
            case Some(i) =>
                iterations = i
                if (i <= 0) {
                    throw SqlException("invalid SCRAM iteration count(${i}) received from server")
                }
        }
        if (clientAndServerNonce.size <= clientNonce.size) {
            throw SqlException("invalid SCRAM nonce: did not include server nonce")
        }
        if (clientAndServerNonce[0..clientNonce.size] != clientNonce) {
            throw SqlException(
                "invalid SCRAM nonce(${clientAndServerNonce[0..clientNonce.size]}): did not start with client nonce(${clientNonce})"
            )
        }
    }
    func recvFinalMsg(data: Array<Byte>) {
        if (!startWith(data, b"v=")) {
            throw SqlException("invalid SCRAM server-final-message received from server")
        }
        let serverSignature = data[2..]
        if (subtle.constantTimeCompare(serverSignature, computeServerSignature(saltedPassword, authMessage)) != 1) {
            throw SqlException("invalid SCRAM ServerSignature received from server")
        }
    }
    func computeClientProof(saltedPassword: Array<Byte>, authMessage: Array<Byte>) {
        let clientKey = HMac.digest(SHA256.new, saltedPassword, b"Client Key")
        let storedKey = SHA256.digest(clientKey)
        let clientSignature = HMac.digest(SHA256.new, storedKey, authMessage)
        let clientProof = Array<Byte>(clientSignature.size, item: 0)
        for (i in 0..clientSignature.size) {
            clientProof[i] = clientKey[i] ^ clientSignature[i]
        }
        let buf = Array<Byte>(encodedLen(clientProof.size), item: 0)
        let b64 = toBase64String(clientProof)
        buf[..] = b64.toUtf8Array()
        return buf
    }
    func computeServerSignature(saltedPassword: Array<Byte>, authMessage: Array<Byte>): Array<Byte> {
        let serverKey = HMac.digest(SHA256.new, saltedPassword, b"Server Key")
        let serverSignature = HMac.digest(SHA256.new, serverKey, authMessage)
        let buf = Array<Byte>(encodedLen(serverSignature.size), item: 0)
        let b64 = toBase64String(serverSignature)
        buf[..] = b64.toUtf8Array()
        return buf
    }
    public func serialize(): DataModel {
        return DataModelStruct().add(field<Array<String>>("mechanisms", mechanisms)).add(
            field<String>("password", String.fromUtf8(password))).add(
            field<String>("clientNonce", String.fromUtf8(clientNonce))).add(
            field<String>("clientFirstMessageBare", String.fromUtf8(clientFirstMessageBare))).add(
            field<String>("serverFirstMessage", String.fromUtf8(serverFirstMessage))).add(
            field<String>("clientAndServerNonce", String.fromUtf8(clientAndServerNonce))).add(
            field<String>("salt", toHexString(salt))).add(field<Int64>("iterations", iterations)).add(
            field<String>("saltedPassword", toHexString(saltedPassword))).add(
            field<String>("authMessage", String.fromUtf8(authMessage)))
    }
    public static func deserialize(dm: DataModel): scramClient {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = scramClient([], "")
        return result
    }
    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
