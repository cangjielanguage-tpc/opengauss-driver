package sm

from std import io.*
from encoding import hex.*
import crypto.{Hash}

/**
 * 国密算法SM3
 * SM3 消息摘要。可以用MD5作为对比理解。该算法已公开。校验结果为256位。
 * 基于： https://github.com/gotoworld/hsd-cipher-sm
 */
struct SM3Context {
    let state: Array<UInt32>
    let bytes: Array<UInt32>
    let buffer: Array<UInt8>

    public SM3Context() {
        this.state = Array<UInt32>(8, item: 0)
        this.bytes = Array<UInt32>(2, item: 0)
        this.buffer = Array<UInt8>(64, item: 0)
    }
}

public class SM3 <: Hash {
    var context = SM3Context()

    /* The bytes of SM3 algorithm block */
    public static let SM3_BLOCK_SIZE = 64

    /* The bytes of SM3 algorithm hash value */
    public static let SM3_HASH_SIZE = 32

    /* The bits of SM3 algorithm hash value */
    public static let SM3_HASH_BITS = 256
    public static func new(): Hash {
        return SM3()
    }
    public init() {
        reset()
    }
    public prop let AlgorithmName: String {
        get() {
            return "SM3"
        }
    }
    public prop let size: Int64 {
        get() {
            return SM3_HASH_SIZE
        }
    }
    public prop let blockSize: Int64 {
        get() {
            return SM3_BLOCK_SIZE
        }
    }
    public func reset(): Unit {
        doInit(context)
    }
    public func update(buffer: Array<Byte>): Unit {
        doupdate(context, buffer)
    }
    public func final(): Array<Byte> {
        let digest = Array<UInt8>(SM3_HASH_SIZE, item: 0)
        doFinal(context, digest)
        return digest
    }

    /**
     * 计算字符串 SM3 值
     */
    public static func digest(src: String): String {
        var h = SM3()
        h.update(src.toUtf8Array())
        return toHexString(h.final())
    }
    public static func digest(buf: Array<UInt8>): Array<UInt8> {
        var h = SM3()
        h.update(buf)
        return h.final()
    }

    /**
     * 计算流的 SM3 值
     */
    public static func digest(stream: InputStream): String {
        var h = SM3()
        let buf = Array<UInt8>(1024, {i => 0})

        // let tempBuf = RefArray<UInt8>(1024, {i =>0})
        var count = stream.read(buf)
        while (count > 0) {
            // for(i in 0..count){
            //     buf[i] = tempBuf[i]
            // }
            h.update(buf[0..count])
            count = stream.read(buf)
        }
        return toHexString(h.final())
    }
    private static func rol(value: UInt32, bits: UInt32): UInt32 {
        return UInt32(((value) << (bits)) | ((value) >> (32 - (bits))))
    }

    private static func P0(x: UInt32): UInt32 {
        return x ^ rol(x, 9) ^ rol(x, 17)
    }

    private static func P1(x: UInt32): UInt32 {
        return x ^ rol(x, 15) ^ rol(x, 23)
    }

    private static func FF1(a: UInt32, b: UInt32, c: UInt32): UInt32 {
        return UInt32(a ^ b ^ c)
    }

    private static func FF2(a: UInt32, b: UInt32, c: UInt32): UInt32 {
        return UInt32((a & b) | (a & c) | (b & c))
    }

    private static func GG1(e: UInt32, f: UInt32, g: UInt32): UInt32 {
        return UInt32(e ^ f ^ g)
    }

    private static func GG2(e: UInt32, f: UInt32, g: UInt32): UInt32 {
        return UInt32((e & f) | ((!e) & g))
    }

    // XOR two UInt8 arrays with the same length.
    private static func xor(right: Array<UInt8>, left: Array<UInt8>): Array<UInt8> {
        let len = right.size;
        let result = Array<UInt8>(len, item: 0);
        for (i in 0..len) {
            result[i] = (right[i] ^ left[i])
        }
        return result
    }

    // concatenate two arrays.
    private static func concatenate(prev: Array<UInt8>, next: Array<UInt8>): Array<UInt8> {
        let len = prev.size + next.size
        return Array<UInt8>(len, {
                i => if (i < prev.size) {
                    prev[i]
                } else {
                    next[i - prev.size]
                }
            });
    }

    /* Hash a single 512-bit block. This is the core of the algorithm. */
    @overflowWrapping
    private static func transform(state: Array<UInt32>, buffer: Array<UInt8>, start: Int64): Unit {
        var tmp: UInt32
        var ss1: UInt32
        var ss2: UInt32
        var tt1: UInt32
        var tt2: UInt32
        var W = Array<UInt32>(68, item: 0);
        var W1 = Array<UInt32>(64, item: 0);

        /* Copy context.state to working vars */
        var a = state[0]
        var b = state[1]
        var c = state[2]
        var d = state[3]
        var e = state[4]
        var f = state[5]
        var g = state[6]
        var h = state[7]

        /* get W0~W67  */
        for (j in 0..16) {
            W[j] = (UInt32(buffer[start + j * 4]) << 24) | (UInt32(buffer[start + j * 4 + 1]) << 16) | (UInt32(buffer[start+
                        j * 4 + 2]) << 8) | UInt32(buffer[start + j * 4 + 3])
        }
        for (j in 16..68) {
            tmp = rol(W[j - 3], 15) ^ W[j - 9] ^ W[j - 16]
            W[j] = P1(tmp) ^ rol(W[j - 13], 7) ^ W[j - 6]
        }
        for (j in 0..64) {
            W1[j] = W[j] ^ W[j + 4]
        }

        /* 63 rounds of operations each. */
        var j: UInt32 = 0
        do {
            tmp = if (j == 0) {
                rol(a, 12) + e + UInt32(0x79cc4519)
            } else {
                rol(a, 12) + e + rol(UInt32(0x79cc4519), j)
            }
            ss1 = rol(tmp, 7)
            ss2 = ss1 ^ rol(a, 12)
            tt1 = FF1(a, b, c) + d + ss2 + W1[Int64(j)]
            tt2 = GG1(e, f, g) + h + ss1 + W[Int64(j)]
            d = c
            c = rol(b, 9)
            b = a
            a = tt1
            h = g
            g = rol(f, 19)
            f = e
            e = P0(tt2)
            j++
        } while (j < 16)

        do {
            let i = j % 32
            tmp = if (i == 0) {
                rol(a, 12) + e + 0x7a879d8a
            } else {
                rol(a, 12) + e + rol(0x7a879d8a, i)
            }
            ss1 = rol(tmp, 7)
            ss2 = ss1 ^ rol(a, 12)
            tt1 = FF2(a, b, c) + d + ss2 + W1[Int64(j)]
            tt2 = GG2(e, f, g) + h + ss1 + W[Int64(j)]
            d = c
            c = rol(b, 9)
            b = a
            a = tt1
            h = g
            g = rol(f, 19)
            f = e
            e = P0(tt2)
            j++
        } while (j < 64)

        /* Add the working vars back into context.state[] */
        state[0] ^= a
        state[1] ^= b
        state[2] ^= c
        state[3] ^= d
        state[4] ^= e
        state[5] ^= f
        state[6] ^= g
        state[7] ^= h
    }

    /* Initialize new context */
    private static func doInit(context: SM3Context): Unit {
        /* SM3 initialization constants */
        context.state[0] = 0x7380166f
        context.state[1] = 0x4914b2b9
        context.state[2] = 0x172442d7
        context.state[3] = 0xda8a0600
        context.state[4] = 0xa96f30bc
        context.state[5] = 0x163138aa
        context.state[6] = 0xe38dee4d
        context.state[7] = 0xb0fb0e4e
        context.bytes[0] = 0
        context.bytes[1] = 0
    }

    private static func doupdate(context: SM3Context, data: Array<UInt8>): Unit {
        var len = UInt32(data.size)
        var j = (context.bytes[0] >> 3) & 63
        var i = 0
        context.bytes[0] += len << 3
        if ((context.bytes[0]) < (len << 3)) {
            context.bytes[1] += 1
        }

        context.bytes[1] += (len >> 29)
        if ((j + len) > 63) {
            i = 64 - Int64(j)
            data.copyTo(context.buffer, 0, Int64(j), Int64(i));
            transform(context.state, context.buffer, 0);
            while (Int64(len) - i >= Int64((SM3_BLOCK_SIZE))) {
                transform(context.state, data, i);
                i += SM3_BLOCK_SIZE
            }
            j = 0
        } else {
            i = 0
        }

        if (i < Int64(len)) {
            data.copyTo(context.buffer, i, Int64(j), Int64(len) - i);
        }
    }

    /* Add padding and return the message digest. */
    private static func doFinal(context: SM3Context, digest: Array<UInt8>): Unit {
        let finalbytes = Array<UInt8>(8, item: 0);

        for (i in 0..8) {
            /* Endian independent */
            finalbytes[i] = UInt8((context.bytes[if (i >= 4) {
                        0
                    } else {
                        1
                    }] >> ((3 - (i & 3)) * 8)) & 255)
        }

        doupdate(context, [0x80]);

        while ((context.bytes[0] & 504) != 448) {
            doupdate(context, [0]);
        }

        /* Should cause a transform() */
        doupdate(context, finalbytes);

        for (i in 0..32) {
            digest[i] = UInt8((context.state[i >> 2] >> ((3 - (i & 3)) * 8)) & 255)
        }
    }
}
