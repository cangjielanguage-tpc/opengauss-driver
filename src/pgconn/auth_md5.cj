package pgconn

from zuchongzhi import crypto.digests.{MD5}

func authMd5(username: String, password: String, salt: Array<Byte>): String {
    // concat('md5', md5(concat(md5(concat(password, username)), random-salt)))
    return "md5" + MD5.digest(MD5.digest(password + username) + unsafe { String.fromUtf8Unchecked(salt) })
}
