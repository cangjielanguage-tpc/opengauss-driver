package pgconn

from encoding import hex.*
from zuchongzhi import crypto.digests.{SHA1, SM3, SHA256}
from zuchongzhi import bits.{xor}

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
    let k = kdf.PBKDF2.key(password.toArray(), saltBytes, iter, 32, zuchongzhi.crypto.digests.SHA1.new)
    let serverKey = HMac.digest(zuchongzhi.crypto.digests.SHA256.new, k, b"Sever Key")
    let clientKey = HMac.digest(zuchongzhi.crypto.digests.SHA256.new, k, b"Client Key")

    let storedKey: Array<UInt8>
    if (method == "sha256") {
        storedKey = zuchongzhi.crypto.digests.SHA256.digest(clientKey)
    } else if (method == "sm3") {
        storedKey = SM3.digest(clientKey)
    } else {
        storedKey = clientKey
    }

    let tokenBytes = hex.fromHexString(token) ?? []

    let clientSignature = HMac.digest(zuchongzhi.crypto.digests.SHA256.new, serverKey, tokenBytes)
    if (serverSignature != "" && serverSignature != toHexString(clientSignature)) {
        return ""
    }
    let hmacResult = HMac.digest(zuchongzhi.crypto.digests.SHA256.new, storedKey, tokenBytes)
    let h = clientKey.clone()
    xor(h, hmacResult)

    return toHexString(h)
}
