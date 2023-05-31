package crypto.digests

/**
 * sha256 散列算法
 * 算法参考文档： https://datatracker.ietf.org/doc/html/rfc4634
 * 基于： https://github.com/B-Con/crypto-algorithms
 */
public struct SHA256 <: Hash & Clonable<SHA256> {
    var data: Array<UInt8> = Array<UInt8>(64, {i => 0})
    var datalen: Int64 = 0
    var bitlen: Int64 = 0
    var state: Array<UInt32> = []
    let k: Array<UInt32> = [
        0x428a2f98,
        0x71374491,
        0xb5c0fbcf,
        0xe9b5dba5,
        0x3956c25b,
        0x59f111f1,
        0x923f82a4,
        0xab1c5ed5,
        0xd807aa98,
        0x12835b01,
        0x243185be,
        0x550c7dc3,
        0x72be5d74,
        0x80deb1fe,
        0x9bdc06a7,
        0xc19bf174,
        0xe49b69c1,
        0xefbe4786,
        0x0fc19dc6,
        0x240ca1cc,
        0x2de92c6f,
        0x4a7484aa,
        0x5cb0a9dc,
        0x76f988da,
        0x983e5152,
        0xa831c66d,
        0xb00327c8,
        0xbf597fc7,
        0xc6e00bf3,
        0xd5a79147,
        0x06ca6351,
        0x14292967,
        0x27b70a85,
        0x2e1b2138,
        0x4d2c6dfc,
        0x53380d13,
        0x650a7354,
        0x766a0abb,
        0x81c2c92e,
        0x92722c85,
        0xa2bfe8a1,
        0xa81a664b,
        0xc24b8b70,
        0xc76c51a3,
        0xd192e819,
        0xd6990624,
        0xf40e3585,
        0x106aa070,
        0x19a4c116,
        0x1e376c08,
        0x2748774c,
        0x34b0bcb5,
        0x391c0cb3,
        0x4ed8aa4a,
        0x5b9cca4f,
        0x682e6ff3,
        0x748f82ee,
        0x78a5636f,
        0x84c87814,
        0x8cc70208,
        0x90befffa,
        0xa4506ceb,
        0xbef9a3f7,
        0xc67178f2
    ]

    var hash: Array<UInt8> = Array<UInt8>(32, {i => 0})

    public init() {
        reset()
    }
    public static func new(): Hash {
        return SHA256()
    }
    public prop let AlgorithmName: String {
        get() {
            return "SHA256"
        }
    }
    public prop let size: Int64 {
        get() {
            return 32
        }
    }
    public prop let blockSize: Int64 {
        get() {
            return 64
        }
    }
    public mut func reset(): Unit {
        state = [
            0x6a09e667,
            0xbb67ae85,
            0x3c6ef372,
            0xa54ff53a,
            0x510e527f,
            0x9b05688c,
            0x1f83d9ab,
            0x5be0cd19
        ]
        datalen = 0
        bitlen = 0
    }
    public mut func final(): Array<UInt8> {
        var s = clone()
        return s.checkSum()
    }
    public func clone(): SHA256 {
        var s = SHA256()
        s.data = this.data.clone()
        s.state = this.state.clone()
        s.datalen = this.datalen
        s.bitlen = this.bitlen
        return s
    }

    /**
     * 计算字符串 sha256 值
     */
    public static func digest(src: String): String {
        var sha256 = SHA256()
        let buf = src.toUtf8Array()
        sha256.update(buf)
        return toHexString(sha256.final())
    }
    public static func digest(buf: Array<UInt8>): Array<UInt8> {
        var sha256 = SHA256()
        sha256.update(buf)
        return sha256.final()
    }

    /**
     * 计算流的 sha256 值
     */
    public static func digest(stream: InputStream): String {
        var sha256 = SHA256()
        let buf = Array<UInt8>(1024, {i => 0})

        // let tempBuf = RefArray<UInt8>(1024, {i =>0})
        var count = stream.read(buf)
        while (count > 0) {
            // for(i in 0..count){
            //     buf[i] = tempBuf[i]
            // }
            sha256.update(buf[0..count])
            count = stream.read(buf)
        }
        return toHexString(sha256.final())
    }

    private func ROTLEFT(a: UInt32, b: UInt32): UInt32 {
        ((a << b) | (a >> (32 - b)))
    }
    private func ROTRIGHT(a: UInt32, b: UInt32): UInt32 {
        (((a) >> (b)) | ((a) << (32 - (b))))
    }

    private func CH(x: UInt32, y: UInt32, z: UInt32): UInt32 {
        (((x) & (y)) ^ (!(x) & (z)))
    }
    private func MAJ(x: UInt32, y: UInt32, z: UInt32): UInt32 {
        (((x) & (y)) ^ ((x) & (z)) ^ ((y) & (z)))
    }
    private func EP0(x: UInt32): UInt32 {
        (ROTRIGHT(x, 2) ^ ROTRIGHT(x, 13) ^ ROTRIGHT(x, 22))
    }
    private func EP1(x: UInt32): UInt32 {
        (ROTRIGHT(x, 6) ^ ROTRIGHT(x, 11) ^ ROTRIGHT(x, 25))
    }
    private func SIG0(x: UInt32): UInt32 {
        (ROTRIGHT(x, 7) ^ ROTRIGHT(x, 18) ^ ((x) >> 3))
    }
    private func SIG1(x: UInt32): UInt32 {
        (ROTRIGHT(x, 17) ^ ROTRIGHT(x, 19) ^ ((x) >> 10))
    }

    public mut func update(buffer: Array<UInt8>) {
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

    @OverflowWrapping
    mut func checkSum(): Array<UInt8> {
        var i: Int64 = (this.datalen)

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
            hash[j + 20] = UInt8((this.state[5] >> (24 - j * 8)) & 0x000000ff)
            hash[j + 24] = UInt8((this.state[6] >> (24 - j * 8)) & 0x000000ff)
            hash[j + 28] = UInt8((this.state[7] >> (24 - j * 8)) & 0x000000ff)
        }
        return hash
    }

    @OverflowWrapping
    private func transform() {
        var j: Int64 = 0

        var m: Array<UInt32> = Array<UInt32>(64, {i => 0})
        for (i in 0..16) {
            m[i] = (UInt32(this.data[j]) << 24) + (UInt32(this.data[j + 1]) << 16) + (UInt32(this.data[j + 2]) << 8) +
                UInt32(this.data[j + 3])
            j = j + 4
        }

        for (i in 16..64) {
            m[i] = UInt32((SIG1(m[i - 2])) + (m[i - 7]) + (SIG0(m[i - 15])) + (m[i - 16]))
        }

        var a: UInt32 = this.state[0]
        var b: UInt32 = this.state[1]
        var c: UInt32 = this.state[2]
        var d: UInt32 = this.state[3]
        var e: UInt32 = this.state[4]
        var f: UInt32 = this.state[5]
        var g: UInt32 = this.state[6]
        var h: UInt32 = this.state[7]
        var t: UInt32 = 0

        for (i in 0..64) {
            var t1 = ((h) + (EP1(e)) + (CH(e, f, g)) + (k[i]) + (m[i]))
            var t2 = ((EP0(a)) + (MAJ(a, b, c)))
            h = g
            g = f
            f = e
            e = ((d) + (t1))
            d = c
            c = b
            b = a
            a = ((t1) + (t2))
        }

        this.state[0] = this.state[0] + a
        this.state[1] = this.state[1] + b
        this.state[2] = this.state[2] + c
        this.state[3] = this.state[3] + d
        this.state[4] = this.state[4] + e
        this.state[5] = this.state[5] + f
        this.state[6] = this.state[6] + g
        this.state[7] = this.state[7] + h
    }
}
