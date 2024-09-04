package pgconn

from std import crypto.digest.*
from crypto import digest.{MD5, SHA256}

func authMd5(username: String, password: String, salt: Array<Byte>): String {
    // concat('md5', md5(concat(md5(concat(password, username)), random-salt)))
    var md5 = MD5()
    var pu = toHexString(digest(md5, password + username))
    return "md5" + toHexString(digest(md5, pu + unsafe { String.fromUtf8Unchecked(salt) }))
}

func authSha256(username: String, password: String, token: Array<Byte>, salt: Array<Byte>): String {
    let sha256 = SHA256()
    sha256.write(password.toArray())
    sha256.write(token)
    let temp_md = sha256.finish()
    sha256.reset()
    sha256.write((toHexString(temp_md) + toHexString(token)).toArray())
    sha256.write(salt)
    return "sha256" + toHexString(sha256.finish())
}

func authMd5Sha256(username: String, password: String, salt: Array<Byte>): String {
    var md5 = MD5()
    md5.write(password.toArray())
    md5.write(username.toArray())
    let temp_md = md5.finish()
    let sha256 = SHA256()
    sha256.write(toHexString(temp_md).toArray())
    sha256.write(salt)
    return "sha256" + toHexString(sha256.finish())
}
