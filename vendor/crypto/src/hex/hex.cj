package hex

let hextable = b"0123456789abcdef"
let reverseHexTable = "" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{00}\u{01}\u{02}\u{03}\u{04}\u{05}\u{06}\u{07}\u{08}\u{09}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{0a}\u{0b}\u{0c}\u{0d}\u{0e}\u{0f}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{0a}\u{0b}\u{0c}\u{0d}\u{0e}\u{0f}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}" +
    "\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}\u{ff}"

public func encodedLen(n: Int64): Int64 {
    return n * 2
}

public func encode(dst: Array<Byte>, src: Array<Byte>): Int64 {
    var j = 0
    for (v in src) {
        dst[j] = hextable[Int64(v >> 4)]
        dst[j + 1] = hextable[Int64(v & 0x0f)]
        j += 2
    }
    return src.size * 2
}

public func decodedLen(x: Int64): Int64 {
    return x / 2
}

public func decode(dst: Array<Byte>, src: Array<Byte>): Int64 {
    var i = 0
    var j = 1
    for (j in 1..src.size : 2) {
        var p = src[j - 1]
        var q = src[j]

        var a = reverseHexTable[Int64(p)]
        var b = reverseHexTable[Int64(q)]
        if (UInt32(a) > 0x0f) {
            throw Exception("invalid byte: ${p}")
            return i
        }
        if (UInt32(b) > 0x0f) {
            throw Exception("invalid byte: ${q}")
            return i
        }
        dst[i] = UInt8((UInt32(a) << 4) | UInt32(b))
        i++
    }
    if (src.size % 2 == 1) {
        // Check for invalid char before reporting bad length,
        // since the invalid char (if present) is an earlier problem.
        if (UInt32(reverseHexTable[Int64(src[j - 1])]) > 0x0f) {
            throw Exception("invalid byte: ${src[j-1]}")
            return i
        }
        throw Exception("odd length hex string")
        return i
    }
    return i
}

public func toHexString(src: Array<Byte>): String {
    var dst = Array<Byte>(encodedLen(src.size), item: 0)
    encode(dst, src)
    return String.fromUtf8(dst)
}

public func fromHexString(s: String): ?Array<Byte> {
    var src = s.toUtf8Array()
    try {
        let n = decode(src, src)
        return src[..n]
    } catch (e: Exception) {
        return None
    }
}
