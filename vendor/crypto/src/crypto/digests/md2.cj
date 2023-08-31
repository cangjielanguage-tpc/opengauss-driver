package crypto.digests

/**
 * md2 散列算法
 * 算法参考文档： https://datatracker.ietf.org/doc/html/rfc1319
 * 基于： https://github.com/B-Con/crypto-algorithms
 */
public class MD2 <: Hash & Clonable<MD2> {
    var data: Array<UInt8> = Array<UInt8>(16, item: 0)
    var state: Array<UInt8> = Array<UInt8>(48, item: 0)
    var checksum: Array<UInt8> = Array<UInt8>(16, item: 0)
    var len = 0
    var hash: Array<UInt8> = Array<UInt8>(16, item: 0)

    // 256
    let sList: Array<UInt8> = [
        41,
        46,
        67,
        201,
        162,
        216,
        124,
        1,
        61,
        54,
        84,
        161,
        236,
        240,
        6,
        19,
        98,
        167,
        5,
        243,
        192,
        199,
        115,
        140,
        152,
        147,
        43,
        217,
        188,
        76,
        130,
        202,
        30,
        155,
        87,
        60,
        253,
        212,
        224,
        22,
        103,
        66,
        111,
        24,
        138,
        23,
        229,
        18,
        190,
        78,
        196,
        214,
        218,
        158,
        222,
        73,
        160,
        251,
        245,
        142,
        187,
        47,
        238,
        122,
        169,
        104,
        121,
        145,
        21,
        178,
        7,
        63,
        148,
        194,
        16,
        137,
        11,
        34,
        95,
        33,
        128,
        127,
        93,
        154,
        90,
        144,
        50,
        39,
        53,
        62,
        204,
        231,
        191,
        247,
        151,
        3,
        255,
        25,
        48,
        179,
        72,
        165,
        181,
        209,
        215,
        94,
        146,
        42,
        172,
        86,
        170,
        198,
        79,
        184,
        56,
        210,
        150,
        164,
        125,
        182,
        118,
        252,
        107,
        226,
        156,
        116,
        4,
        241,
        69,
        157,
        112,
        89,
        100,
        113,
        135,
        32,
        134,
        91,
        207,
        101,
        230,
        45,
        168,
        2,
        27,
        96,
        37,
        173,
        174,
        176,
        185,
        246,
        28,
        70,
        97,
        105,
        52,
        64,
        126,
        15,
        85,
        71,
        163,
        35,
        221,
        81,
        175,
        58,
        195,
        92,
        249,
        206,
        186,
        197,
        234,
        38,
        44,
        83,
        13,
        110,
        133,
        40,
        132,
        9,
        211,
        223,
        205,
        244,
        65,
        129,
        77,
        82,
        106,
        220,
        55,
        200,
        108,
        193,
        171,
        250,
        36,
        225,
        123,
        8,
        12,
        189,
        177,
        74,
        120,
        136,
        149,
        139,
        227,
        99,
        232,
        109,
        233,
        203,
        213,
        254,
        59,
        0,
        29,
        57,
        242,
        239,
        183,
        14,
        102,
        88,
        208,
        228,
        166,
        119,
        114,
        248,
        235,
        117,
        75,
        10,
        49,
        68,
        80,
        180,
        143,
        237,
        31,
        26,
        219,
        153,
        141,
        51,
        159,
        17,
        131,
        20
    ]
    let s: Array<UInt8> = Array<UInt8>(sList)
    public static func new(): Hash {
        return MD2()
    }
    public prop AlgorithmName: String {
        get() {
            return "MD2"
        }
    }
    public prop size: Int64 {
        get() {
            return 16
        }
    }
    public prop blockSize: Int64 {
        get() {
            return 16
        }
    }
    public func reset(): Unit {
        data = Array<UInt8>(16, item: 0)
        state = Array<UInt8>(48, item: 0)
        checksum = Array<UInt8>(16, item: 0)
        len = 0
    }

    /**
     * 计算字符串 md2 值
     */
    public static func digest(src: String) {
        var md2 = MD2()
        let buf = src.toUtf8Array()
        md2.update(buf)
        return toHexString(md2.final())
    }
    public static func digest(buf: Array<UInt8>): Array<UInt8> {
        var md2 = MD2()
        md2.update(buf)
        return md2.final()
    }

    /**
     * 计算流的 md2 值
     */
    public static func digest(stream: InputStream): String {
        var md2 = MD2()
        let buf = Array<UInt8>(1024, item: 0)

        // let tempBuf = Array<UInt8>(1024, {i =>0})
        var count = stream.read(buf)
        while (count > 0) {
            // for(i in 0..count){
            //     buf[i] = tempBuf[i]
            // }
            md2.update(buf[0..count])
            count = stream.read(buf)
        }
        return toHexString(md2.final())
    }

    @OverflowWrapping
    private func transform(other: Array<UInt8>) {
        for (j in 0..16) {
            this.state[j + 16] = other[j]
            this.state[j + 32] = (this.state[j + 16] ^ this.state[j])
        }

        var t: UInt8 = 0
        for (j in 0..18) {
            for (k in 0..48) {
                this.state[k] = UInt8(this.state[k]) ^ UInt8(s[Int64(t)])
                t = this.state[k]
            }
            t = (t + UInt8(j)) & 0xFF
        }

        t = this.checksum[15]
        for (j in 0..16) {
            this.checksum[j] = UInt8(this.checksum[j]) ^ UInt8(s[Int64(other[j] ^ t)])
            t = this.checksum[j]
        }
    }

    public func update(other: Array<UInt8>) {
        for (i in 0..other.size) {
            this.data[this.len] = other[i]
            this.len += 1
            if (this.len == 16) {
                transform(this.data)
                this.len = 0
            }
        }
    }
    public func final(): Array<UInt8> {
        let s = clone()
        return s.checkSum()
    }
    public func clone(): MD2 {
        var s = MD2()
        s.data = this.data.clone()
        s.state = this.state.clone()
        s.checksum = this.checksum.clone()
        s.len = this.len
        return s
    }

    @OverflowWrapping
    func checkSum(): Array<UInt8> {
        var to_pad = UInt8(16 - this.len)
        while (this.len < 16) {
            this.data[this.len] = to_pad
            this.len += 1
        }

        transform(this.data)
        transform(this.checksum)

        for (i in 0..16) {
            this.hash[i] = this.state[i]
        }
        return hash
    }
}
