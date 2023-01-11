package pgconn

from crypto import enc.*
from crypto import hash.Hash
from crypto import sm.*
from crypto import bits.xor
from encoding import hex.*

func getKeyFromHmacSha256(key: Array<UInt8>, data: Array<UInt8>): Array<UInt8> {
    let hmac = HMac(Sha256, key)
    hmac.update(data)
    return hmac.final()
}

func getSha256(data: Array<UInt8>): Array<UInt8> {
    let h = enc.SHA256()
    h.update(data)
    return h.final()
}

func getSM3(data: Array<UInt8>): Array<UInt8> {
    let h = sm.SM3()
    h.update(data)
    return h.final()
}

func generateKFromPBKDF2(password: String, salt: String, iter: Int64): Array<Byte> {
    let random32code = hex.fromHexString(salt) ?? []
    let pwdEnc = enc.pbkdf2(password.toUtf8Array(), random32code, iter, 32, enc.Sha1)
    return pwdEnc
}

public func RFC5802Algorithm(
    password: String,
    random64code: String,
    token: String,
    serverSignature: String,
    serverIteration: Int64,
    method: String
): String {
    var iter = 2048
    if (serverIteration > 0) {
        iter = serverIteration
    }
    let k = generateKFromPBKDF2(password, random64code, iter)
    let serverKey = getKeyFromHmacSha256(k, b"Sever Key")
    let clientKey = getKeyFromHmacSha256(k, b"Client Key")

    let storedKey: Array<UInt8>
    if (method == "sha256") {
        storedKey = getSha256(clientKey)
    } else if (method == "sm3") {
        storedKey = getSM3(clientKey)
    } else {
        storedKey = clientKey
    }

    let tokenByte = hex.fromHexString(token) ?? []

    let clientSignature = getKeyFromHmacSha256(serverKey, tokenByte)
    if (serverSignature != "" && serverSignature != toHexString(clientSignature)) {
        return ""
    }
    let hmacResult = getKeyFromHmacSha256(storedKey, tokenByte)
    let h = clientKey.clone()
    xor(h, hmacResult)

    return toHexString(h)
}
