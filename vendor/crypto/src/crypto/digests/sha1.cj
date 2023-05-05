package crypto.digests

/**
 * sha1 散列算法
 * 算法参考文档： https://tools.ietf.org/html/rfc3174
 * 基于： https://github.com/B-Con/crypto-algorithms
 */
public class SHA1 <: Hash & Clonable<SHA1> {
    var data: Array<UInt8> = Array<UInt8>(64, {i => 0})
    var datalen: Int64 = 0
    var bitlen: Int64 = 0
    var state: Array<UInt32> = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xc3d2e1f0]
    var k: Array<UInt32> = [0x5a827999, 0x6ed9eba1, 0x8f1bbcdc, 0xca62c1d6]
    var hash: Array<UInt8> = Array<UInt8>(20, {i => 0})
    public static func new(): Hash {
        return SHA1()
    }
    public prop let AlgorithmName: String {
        get() {
            return "SHA1"
        }
    }
    public prop let size: Int64 {
        get() {
            return 20
        }
    }
    public prop let blockSize: Int64 {
        get() {
            return 64
        }
    }
    public func reset(): Unit {
        state = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xc3d2e1f0]
        datalen = 0
        bitlen = 0
    }

    /**
     * 计算字符串 sha1 值
     */
    public static func digest(src: String): String {
        var sha1 = SHA1()
        let buf = src.toUtf8Array()
        sha1.update(buf)
        return toHexString(sha1.final())
    }
    public static func digest(buf: Array<UInt8>): Array<UInt8> {
        var sha1 = SHA1()
        sha1.update(buf)
        return sha1.final()
    }

    /**
     * 计算流的 sha1 值
     */
    public static func digest(stream: InputStream): String {
        var sha1 = SHA1()
        let buf = Array<UInt8>(1024, {i => 0})

        // let tempBuf = RefArray<UInt8>(1024, {i =>0})
        var count = stream.read(buf)
        while (count > 0) {
            // for(i in 0..count){
            //     buf[i] = tempBuf[i]
            // }
            sha1.update(buf[0..count])
            count = stream.read(buf)
        }
        return toHexString(sha1.final())
    }

    private func ROTLEFT(a: UInt32, b: UInt32): UInt32 {
        ((a << b) | (a >> (32 - b)))
    }

    public func update(buffer: Array<UInt8>) {
        for (i in 0..buffer.size) {
            this.data[this.datalen] = buffer[i]
            this.datalen = this.datalen + 1
            if (this.datalen == 64) {
                transform()
                this.bitlen = this.bitlen + 512
                this.datalen = 0
            }
        }
    }
    public func final(): Array<UInt8> {
        let s = clone()
        return s.checkSum()
    }
    public func clone(): SHA1 {
        var s = SHA1()
        s.data = this.data.clone()
        s.state = this.state.clone()
        s.datalen = this.datalen
        s.bitlen = this.bitlen
        return s
    }

    @overflowWrapping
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
        this.data[63] = UInt8(this.bitlen)
        this.data[62] = UInt8(this.bitlen >> 8)
        this.data[61] = UInt8(this.bitlen >> 16)
        this.data[60] = UInt8(this.bitlen >> 24)
        this.data[59] = UInt8(this.bitlen >> 32)
        this.data[58] = UInt8(this.bitlen >> 40)
        this.data[57] = UInt8(this.bitlen >> 48)
        this.data[56] = UInt8(this.bitlen >> 56)
        transform()

        for (j in 0..4) {
            hash[j] = UInt8((this.state[0] >> (24 - j * 8)) & 0x000000ff)
            hash[j + 4] = UInt8((this.state[1] >> (24 - j * 8)) & 0x000000ff)
            hash[j + 8] = UInt8((this.state[2] >> (24 - j * 8)) & 0x000000ff)
            hash[j + 12] = UInt8((this.state[3] >> (24 - j * 8)) & 0x000000ff)
            hash[j + 16] = UInt8((this.state[4] >> (24 - j * 8)) & 0x000000ff)
        }
        return hash
    }

    @overflowWrapping
    private func transform() {
        var j: Int64 = 0

        var m: Array<UInt32> = Array<UInt32>(80, {i => 0})
        for (i in 0..16) {
            m[i] = (UInt32(this.data[j]) << 24) + (UInt32(this.data[j + 1]) << 16) + (UInt32(this.data[j + 2]) << 8) +
                UInt32(this.data[j + 3])
            j = j + 4
        }
        for (i in 16..80) {
            m[i] = (m[i - 3] ^ m[i - 8] ^ m[i - 14] ^ m[i - 16])
            m[i] = (m[i] << 1) | (m[i] >> 31)
        }

        var a: UInt32 = this.state[0]
        var b: UInt32 = this.state[1]
        var c: UInt32 = this.state[2]
        var d: UInt32 = this.state[3]
        var e: UInt32 = this.state[4]
        var t: UInt32 = 0

        for (i in 0..20) {
            t = UInt32((ROTLEFT(a, 5)) + ((b & c) ^ ((!b) & d)) + (e) + (this.k[0]) + (m[i]))
            e = d
            d = c
            c = ROTLEFT(b, 30)
            b = a
            a = t
        }
        for (i in 20..40) {
            t = UInt32((ROTLEFT(a, 5)) + (b ^ c ^ d) + (e) + (this.k[1]) + (m[i]))
            e = d
            d = c
            c = ROTLEFT(b, 30)
            b = a
            a = t
        }
        for (i in 40..60) {
            t = UInt32((ROTLEFT(a, 5)) + ((b & c) ^ (b & d) ^ (c & d)) + (e) + (this.k[2]) + (m[i]))
            e = d
            d = c
            c = ROTLEFT(b, 30)
            b = a
            a = t
        }
        for (i in 60..80) {
            t = UInt32((ROTLEFT(a, 5)) + (b ^ c ^ d) + (e) + (this.k[3]) + (m[i]))
            e = d
            d = c
            c = ROTLEFT(b, 30)
            b = a
            a = t
        }

        this.state[0] = this.state[0] + a
        this.state[1] = this.state[1] + b
        this.state[2] = this.state[2] + c
        this.state[3] = this.state[3] + d
        this.state[4] = this.state[4] + e
    }
}
