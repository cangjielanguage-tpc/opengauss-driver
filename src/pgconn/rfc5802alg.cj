package pgconn

from crypto import enc.*
from crypto import hash.Hash
from crypto import hmac.HMac
from crypto import kdf.*
from crypto import sm.*
from crypto import bits.xor
from encoding import hex.*

public func RFC5802Algorithm(
    password: String,
    salt: String,
    token: String,
    serverSignature: String,
    serverIteration: Int64,
    method: String
): String {
    var iter = 2048
    if (serverIteration > 0) {
        iter = serverIteration
    }
    let saltBytes = hex.fromHexString(salt) ?? []
    let k = kdf.PBKDF2.key(password.toUtf8Array(), saltBytes, iter, 32, enc.SHA1.new)
    let serverKey = HMac.digest(enc.SHA256.new, k, b"Sever Key")
    let clientKey = HMac.digest(enc.SHA256.new, k, b"Client Key")

    let storedKey: Array<UInt8>
    if (method == "sha256") {
        storedKey = enc.SHA256.digest(clientKey)
    } else if (method == "sm3") {
        storedKey = sm.SM3.digest(clientKey)
    } else {
        storedKey = clientKey
    }

    let tokenBytes = hex.fromHexString(token) ?? []

    let clientSignature = HMac.digest(enc.SHA256.new, serverKey, tokenBytes)
    if (serverSignature != "" && serverSignature != toHexString(clientSignature)) {
        return ""
    }
    let hmacResult = HMac.digest(enc.SHA256.new, storedKey, tokenBytes)
    let h = clientKey.clone()
    xor(h, hmacResult)

    return toHexString(h)
}
