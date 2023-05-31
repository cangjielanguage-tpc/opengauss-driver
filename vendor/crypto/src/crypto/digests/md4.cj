package crypto.digests

from std import format.Formatter

/**
 * md4 散列算法
 * 算法参考文档： https://datatracker.ietf.org/doc/html/rfc1320
 * 基于： https://github.com/B-Con/crypto-algorithms
 */
public class MD4 <: Hash & Clonable<MD4> {
    var data: Array<UInt8> = Array<UInt8>(64, {i => 0})
    var datalen: Int64 = 0
    var bitlen: Int64 = 0
    var state: Array<UInt32> = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476]
    var hash: Array<UInt8> = Array<UInt8>(16, {i => 0})
    public static func new(): Hash {
        return MD4()
    }
    public prop let AlgorithmName: String {
        get() {
            return "MD4"
        }
    }
    public prop let size: Int64 {
        get() {
            return 16
        }
    }
    public prop let blockSize: Int64 {
        get() {
            return 64
        }
    }
    public func reset(): Unit {
        state = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476]
        datalen = 0
        bitlen = 0
    }

    /**
     * 计算字符串 md4 值
     */
    public static func digest(src: String): String {
        var md4 = MD4()
        let buf = src.toUtf8Array()
        md4.update(buf)
        return toHexString(md4.final())
    }
    public static func digest(buf: Array<UInt8>): Array<UInt8> {
        var md4 = MD4()
        md4.update(buf)
        return md4.final()
    }

    /**
     * 计算流的 md4 值
     */
    public static func digest(stream: InputStream): String {
        var md4 = MD4()
        let buf = Array<UInt8>(1024, {i => 0})

        // let tempBuf = RefArray<UInt8>(1024, {i =>0})
        var count = stream.read(buf)
        while (count > 0) {
            // for(i in 0..count){
            //     buf[i] = tempBuf[i]
            // }
            md4.update(buf[0..count])
            count = stream.read(buf)
        }
        return toHexString(md4.final())
    }

    private func ROTLEFT(a: UInt32, b: UInt32): UInt32 {
        ((a << b) | (a >> (32 - b)))
    }
    private func F(x: UInt32, y: UInt32, z: UInt32): UInt32 {
        ((y ^ z) & x) ^ z
    }
    private func G(x: UInt32, y: UInt32, z: UInt32): UInt32 {
        (x & y) | (x & z) | (y & z)
    }
    private func H(x: UInt32, y: UInt32, z: UInt32): UInt32 {
        (x ^ y ^ z)
    }

    @OverflowWrapping
    private func FF(a: UInt32, b: UInt32, c: UInt32, d: UInt32, m: UInt32, s: UInt32): UInt32 {
        var a1: UInt32 = a + F(b, c, d) + m
        a1 = ROTLEFT(a1, s)
        return a1
    }

    @OverflowWrapping
    private func GG(a: UInt32, b: UInt32, c: UInt32, d: UInt32, m: UInt32, s: UInt32): UInt32 {
        var a1: UInt32 = a + G(b, c, d) + m + 0x5a827999
        a1 = ROTLEFT(a1, s)
        return a1
    }

    @OverflowWrapping
    private func HH(a: UInt32, b: UInt32, c: UInt32, d: UInt32, m: UInt32, s: UInt32): UInt32 {
        var a1: UInt32 = a + H(b, c, d) + m + 0x6ed9eba1
        a1 = ROTLEFT(a1, s)
        return a1
    }

    public func update(other: Array<UInt8>) {
        for (i in 0..other.size) {
            this.data[this.datalen] = other[i]
            this.datalen = this.datalen + 1
            if (this.datalen == 64) {
                transform()
                this.bitlen = this.bitlen + 512
                this.datalen = 0
            }
        }
    }

    private func toString(): String {
        var rsMsg = ""
        for (a in hash) {
            var msg: String = a.format("02x")
            rsMsg = rsMsg + msg
        }
        return rsMsg
    }
    public func final(): Array<UInt8> {
        let s = clone()
        return s.checkSum()
    }
    public func clone(): MD4 {
        var s = MD4()
        s.data = this.data.clone()
        s.state = this.state.clone()
        s.datalen = this.datalen
        s.bitlen = this.bitlen
        return s
    }

    @OverflowWrapping
    func checkSum(): Array<UInt8> {
        var i: Int64 = this.datalen

        if (this.datalen < 56) {
            // 高位填1，剩余位填0
            this.data[i] = UInt8(0b1000_0000)
            i = i + 1
            while (i < 56) {
                this.data[i] = 0x00
                i = i + 1
            }
        } else {
            this.data[i] = UInt8(0b1000_0000)
            i = i + 1
            while (i < 64) {
                this.data[i] = UInt8(0x00)
                i = i + 1
            }
            transform()
            for (j in 0..56) {
                this.data[j] = 0
            }
        }

        this.bitlen = this.bitlen + (this.datalen * 8)
        this.data[56] = UInt8(this.bitlen)
        this.data[57] = UInt8(this.bitlen >> 8)
        this.data[58] = UInt8(this.bitlen >> 16)
        this.data[59] = UInt8(this.bitlen >> 24)
        this.data[60] = UInt8(this.bitlen >> 32)
        this.data[61] = UInt8(this.bitlen >> 40)
        this.data[62] = UInt8(this.bitlen >> 48)
        this.data[63] = UInt8(this.bitlen >> 56)
        transform()

        for (j in 0..4) {
            hash[j] = UInt8((this.state[0] >> (j * 8)) & 0x000000ff)
            hash[j + 4] = UInt8((this.state[1] >> (j * 8)) & 0x000000ff)
            hash[j + 8] = UInt8((this.state[2] >> (j * 8)) & 0x000000ff)
            hash[j + 12] = UInt8((this.state[3] >> (j * 8)) & 0x000000ff)
        }
        return hash
    }

    @OverflowWrapping
    private func transform() {
        var m: Array<UInt32> = Array<UInt32>(16, {i => 0})

        var j: Int64 = 0
        for (i in 0..16) {
            m[i] = UInt32(this.data[j]) + (UInt32(this.data[j + 1]) << 8) + (UInt32(this.data[j + 2]) << 16) + (UInt32(this.
                data[j + 3]) << 24)
            j += 4
        }
        var a: UInt32 = this.state[0]
        var b: UInt32 = this.state[1]
        var c: UInt32 = this.state[2]
        var d: UInt32 = this.state[3]

        a = FF(a, b, c, d, m[0], 3)
        d = FF(d, a, b, c, m[1], 7)
        c = FF(c, d, a, b, m[2], 11)
        b = FF(b, c, d, a, m[3], 19)
        a = FF(a, b, c, d, m[4], 3)
        d = FF(d, a, b, c, m[5], 7)
        c = FF(c, d, a, b, m[6], 11)
        b = FF(b, c, d, a, m[7], 19)
        a = FF(a, b, c, d, m[8], 3)
        d = FF(d, a, b, c, m[9], 7)
        c = FF(c, d, a, b, m[10], 11)
        b = FF(b, c, d, a, m[11], 19)
        a = FF(a, b, c, d, m[12], 3)
        d = FF(d, a, b, c, m[13], 7)
        c = FF(c, d, a, b, m[14], 11)
        b = FF(b, c, d, a, m[15], 19)

        a = GG(a, b, c, d, m[0], 3)
        d = GG(d, a, b, c, m[4], 5)
        c = GG(c, d, a, b, m[8], 9)
        b = GG(b, c, d, a, m[12], 13)
        a = GG(a, b, c, d, m[1], 3)
        d = GG(d, a, b, c, m[5], 5)
        c = GG(c, d, a, b, m[9], 9)
        b = GG(b, c, d, a, m[13], 13)
        a = GG(a, b, c, d, m[2], 3)
        d = GG(d, a, b, c, m[6], 5)
        c = GG(c, d, a, b, m[10], 9)
        b = GG(b, c, d, a, m[14], 13)
        a = GG(a, b, c, d, m[3], 3)
        d = GG(d, a, b, c, m[7], 5)
        c = GG(c, d, a, b, m[11], 9)
        b = GG(b, c, d, a, m[15], 13)

        a = HH(a, b, c, d, m[0], 3)
        d = HH(d, a, b, c, m[8], 9)
        c = HH(c, d, a, b, m[4], 11)
        b = HH(b, c, d, a, m[12], 15)
        a = HH(a, b, c, d, m[2], 3)
        d = HH(d, a, b, c, m[10], 9)
        c = HH(c, d, a, b, m[6], 11)
        b = HH(b, c, d, a, m[14], 15)
        a = HH(a, b, c, d, m[1], 3)
        d = HH(d, a, b, c, m[9], 9)
        c = HH(c, d, a, b, m[5], 11)
        b = HH(b, c, d, a, m[13], 15)
        a = HH(a, b, c, d, m[3], 3)
        d = HH(d, a, b, c, m[11], 9)
        c = HH(c, d, a, b, m[7], 11)
        b = HH(b, c, d, a, m[15], 15)

        this.state[0] = this.state[0] + a
        this.state[1] = this.state[1] + b
        this.state[2] = this.state[2] + c
        this.state[3] = this.state[3] + d
    }
}
