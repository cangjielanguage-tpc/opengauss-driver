package crypto.digests

/**
 * sha512 散列算法
 * 算法参考文档： https://datatracker.ietf.org/doc/html/rfc4634
 * 基于： https://github.com/B-Con/crypto-algorithms
 */
public class SHA512 <: Hash & Clonable<SHA512> {
    let SHA512_MESSAGE_BLOCK_SIZE = 128
    let SHA512_HASH_SIZE = 64
    let HASH_ARRAY_LEN = 8
    let MAX_VAL: UInt64 = 0xFFFFFFFFFFFFFFFF

    var data: Array<UInt8> = Array<UInt8>(128, {i => 0})
    var curlen: Int64 = 0
    var length: Int64 = 0
    var state: Array<UInt64> = Array<UInt64>(8, {i => 0})
    let k: Array<UInt64> = [
        0x428A2F98D728AE22,
        0x7137449123EF65CD,
        0xB5C0FBCFEC4D3B2F,
        0xE9B5DBA58189DBBC,
        0x3956C25BF348B538,
        0x59F111F1B605D019,
        0x923F82A4AF194F9B,
        0xAB1C5ED5DA6D8118,
        0xD807AA98A3030242,
        0x12835B0145706FBE,
        0x243185BE4EE4B28C,
        0x550C7DC3D5FFB4E2,
        0x72BE5D74F27B896F,
        0x80DEB1FE3B1696B1,
        0x9BDC06A725C71235,
        0xC19BF174CF692694,
        0xE49B69C19EF14AD2,
        0xEFBE4786384F25E3,
        0x0FC19DC68B8CD5B5,
        0x240CA1CC77AC9C65,
        0x2DE92C6F592B0275,
        0x4A7484AA6EA6E483,
        0x5CB0A9DCBD41FBD4,
        0x76F988DA831153B5,
        0x983E5152EE66DFAB,
        0xA831C66D2DB43210,
        0xB00327C898FB213F,
        0xBF597FC7BEEF0EE4,
        0xC6E00BF33DA88FC2,
        0xD5A79147930AA725,
        0x06CA6351E003826F,
        0x142929670A0E6E70,
        0x27B70A8546D22FFC,
        0x2E1B21385C26C926,
        0x4D2C6DFC5AC42AED,
        0x53380D139D95B3DF,
        0x650A73548BAF63DE,
        0x766A0ABB3C77B2A8,
        0x81C2C92E47EDAEE6,
        0x92722C851482353B,
        0xA2BFE8A14CF10364,
        0xA81A664BBC423001,
        0xC24B8B70D0F89791,
        0xC76C51A30654BE30,
        0xD192E819D6EF5218,
        0xD69906245565A910,
        0xF40E35855771202A,
        0x106AA07032BBD1B8,
        0x19A4C116B8D2D0C8,
        0x1E376C085141AB53,
        0x2748774CDF8EEB99,
        0x34B0BCB5E19B48A8,
        0x391C0CB3C5C95A63,
        0x4ED8AA4AE3418ACB,
        0x5B9CCA4F7763E373,
        0x682E6FF3D6B2B8A3,
        0x748F82EE5DEFB2FC,
        0x78A5636F43172F60,
        0x84C87814A1F0AB72,
        0x8CC702081A6439EC,
        0x90BEFFFA23631E28,
        0xA4506CEBDE82BDE9,
        0xBEF9A3F7B2C67915,
        0xC67178F2E372532B,
        0xCA273ECEEA26619C,
        0xD186B8C721C0C207,
        0xEADA7DD6CDE0EB1E,
        0xF57D4F7FEE6ED178,
        0x06F067AA72176FBA,
        0x0A637DC5A2C898A6,
        0x113F9804BEF90DAE,
        0x1B710B35131C471B,
        0x28DB77F523047D84,
        0x32CAAB7B40C72493,
        0x3C9EBE0A15C9BEBC,
        0x431D67C49C100D4C,
        0x4CC5D4BECB3E42B6,
        0x597F299CFC657E2A,
        0x5FCB6FAB3AD6FAEC,
        0x6C44198C4A475817
    ]

    var hash: Array<UInt8> = Array<UInt8>(64, {i => 0})
    public init() {
        reset()
    }
    public static func new(): Hash {
        return SHA512()
    }
    public prop let AlgorithmName: String {
        get() {
            return "SHA512"
        }
    }
    public prop let size: Int64 {
        get() {
            return SHA512_HASH_SIZE
        }
    }
    public prop let blockSize: Int64 {
        get() {
            return SHA512_MESSAGE_BLOCK_SIZE
        }
    }
    public func reset(): Unit {
        state[..] = [
            0x6A09E667F3BCC908,
            0xBB67AE8584CAA73B,
            0x3C6EF372FE94F82B,
            0xA54FF53A5F1D36F1,
            0x510E527FADE682D1,
            0x9B05688C2B3E6C1F,
            0x1F83D9ABFB41BD6B,
            0x5BE0CD19137E2179
        ]
        curlen = 0
        length = 0
    }

    /**
     * 计算字符串 sha512 值
     */
    public static func digest(src: String) {
        var sha512 = SHA512()
        let buf = src.toUtf8Array()
        sha512.update(buf)
        return toHexString(sha512.final())
    }
    public static func digest(buf: Array<UInt8>): Array<UInt8> {
        var sha512 = SHA512()
        sha512.update(buf)
        return sha512.final()
    }

    /**
     * 计算流的 sha512 值
     */
    public static func digest(stream: InputStream): String {
        var sha512 = SHA512()
        let buf = Array<UInt8>(1024, {i => 0})

        var count = stream.read(buf)
        while (count > 0) {
            sha512.update(buf[0..count])
            count = stream.read(buf)
        }
        return toHexString(sha512.final())
    }
    public func update(buffer: Array<UInt8>): Unit {
        var inlen = buffer.size
        length += inlen
        var p = buffer

        if (curlen > 0) {
            let n = copy(data[curlen..], buffer)
            curlen += n
            if (curlen == 128) {
                transform(this, data[..])
                curlen = 0
            }
            if (n == p.size) {
                p = []
            } else {
                p = p[n..]
            }
        }
        if (p.size >= 128) {
            let n = p.size & !(128 - 1)
            transform(this, p[0..n])
            if (n == p.size) {
                p = []
            } else {
                p = p[n..]
            }
        }
        if (p.size > 0) {
            curlen = copy(data, p)
        }
    }
    func checkSum(): Array<Byte> {
        var len = this.length
        let tmp = Array<Byte>(128 + 16, item: 0)
        tmp[0] = 0x80
        var t: Int64
        if (len % 128 < 112) {
            t = 112 - len % 128
        } else {
            t = 128 + 112 - len % 128
        }

        len <<= 3
        let padlen = tmp[0..t + 16]
        padlen[t + 8..t + 8 + 8] = UInt64(len).to_be_bytes()
        update(padlen)
        if (curlen != 0) {
            throw Exception("curlen(${curlen}) != 0")
        }
        for (i in 0..8) {
            hash[8 * i..8 * (i + 1)] = state[i].to_be_bytes()
        }
        return hash
    }
    public func final(): Array<Byte> {
        let s = clone()
        return s.checkSum()
    }
    public func clone(): SHA512 {
        var s = SHA512()
        s.data = this.data.clone()
        s.state = this.state.clone()
        s.curlen = this.curlen
        s.length = this.length
        return s
    }
}

@overflowWrapping
func transform(sha: SHA512, data: Array<Byte>) {
    func ROTLEFT(x: UInt64, k: UInt64): UInt64 {
        let n: UInt64 = 64
        let s = UInt64(k) & (n - 1)
        return ((x << s) | (x >> (n - s)))
    }
    func ROTRIGHT(x: UInt64, k: Int64): UInt64 {
        let n: UInt64 = 64
        let s = UInt64(k) & (n - 1)
        return (((x) >> (s)) | ((x) << (n - s)))
    }
    func CH(x: UInt64, y: UInt64, z: UInt64): UInt64 {
        (((x) & (y)) ^ (!(x) & (z)))
    }
    func MAJ(x: UInt64, y: UInt64, z: UInt64): UInt64 {
        (((x) & (y)) ^ ((x) & (z)) ^ ((y) & (z)))
    }
    func SIGMA0(x: UInt64): UInt64 {
        (ROTRIGHT(x, 28) ^ ROTRIGHT(x, 34) ^ ROTRIGHT(x, 39))
    }
    func SIGMA1(x: UInt64): UInt64 {
        (ROTRIGHT(x, 14) ^ ROTRIGHT(x, 18) ^ ROTRIGHT(x, 41))
    }
    func GAMMA0(x: UInt64): UInt64 {
        (ROTRIGHT(x, 1) ^ ROTRIGHT(x, 8) ^ ((x) >> 7))
    }
    func GAMMA1(x: UInt64): UInt64 {
        (ROTRIGHT(x, 19) ^ ROTRIGHT(x, 61) ^ ((x) >> 6))
    }
    func B2U64(val: UInt8, sh: UInt8): UInt64 {
        return UInt64(val) << sh
    }
    var reg: Array<UInt64> = Array<UInt64>(8, {i => 0})
    var W: Array<UInt64> = Array<UInt64>(80, {i => 0})

    var p = data
    while (p.size >= 128) {
        for (i in 0..8) {
            reg[i] = sha.state[i]
        }

        for (i in 0..16) {
            W[i] = UInt64.from_be(p[8 * i..])
        }

        for (i in 16..80) {
            W[i] = UInt64((GAMMA1(W[i - 2])) + (W[i - 7]) + (GAMMA0(W[i - 15])) + (W[i - 16]))
        }

        func RND(a: UInt64, b: UInt64, c: UInt64, d: UInt64, e: UInt64, f: UInt64, g: UInt64, h: UInt64, i: Int64) {
            var t0 = h + SIGMA1(e) + CH(e, f, g) + sha.k[i] + W[i]
            var t1 = SIGMA0(a) + MAJ(a, b, c)
            var d1 = d + t0
            var h1 = t0 + t1
            return (d1, h1)
        }
        var T1: UInt64
        var T2: UInt64
        for (i in 0..80) {
            T1 = reg[7] + SIGMA1(reg[4]) + CH(reg[4], reg[5], reg[6]) + sha.k[i] + W[i]
            T2 = SIGMA0(reg[0]) + MAJ(reg[0], reg[1], reg[2])
            reg[7] = reg[6]
            reg[6] = reg[5]
            reg[5] = reg[4]
            reg[4] = reg[3] + T1
            reg[3] = reg[2]
            reg[2] = reg[1]
            reg[1] = reg[0]
            reg[0] = T1 + T2
        }
        if (128 == p.size) {
            p = []
        } else {
            p = p[128..]
        }
    }

    for (i in 0..8) {
        sha.state[i] += reg[i]
    }
}
extend UInt64 {
    func to_le_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(8, item: 0)
        for (i in 0..8) {
            dst[i] = UInt8((this >> 8 * (i)) & 0xFF)
        }
        return dst
    }
    func to_be_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(8, item: 0)
        for (i in 0..8) {
            dst[i] = UInt8((this >> 8 * (7 - i)) & 0xFF)
        }
        return dst
    }
    func swap_bytes(): UInt64 {
        return from_le(to_be_bytes())
    }
    static func from_be(b: Array<UInt8>): UInt64 {
        return UInt64(b[7]) | UInt64(b[6]) << 8 | UInt64(b[5]) << 16 | UInt64(b[4]) << 24 | UInt64(b[3]) << 32 |
            UInt64(b[2]) << 40 | UInt64(b[1]) << 48 | UInt64(b[0]) << 56
    }
    static func from_le(b: Array<UInt8>): UInt64 {
        return UInt64(b[0]) | UInt64(b[1]) << 8 | UInt64(b[2]) << 16 | UInt64(b[3]) << 24 | UInt64(b[4]) << 32 |
            UInt64(b[5]) << 40 | UInt64(b[6]) << 48 | UInt64(b[7]) << 56
    }
}
