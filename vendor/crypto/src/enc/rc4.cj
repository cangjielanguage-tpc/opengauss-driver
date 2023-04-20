package enc

/**
 * rc4算法
 * 基于： https://github.com/B-Con/crypto-algorithms
 */
public class RC4 {
    var state: Array<Byte> = Array<Byte>(256, {i => 0})
    init() {}

    @overflowWrapping
    public static func new(key: Array<Byte>): RC4 {
        let cipher = RC4()
        var len = key.size
        for (i in 0..256) {
            cipher.state[i] = UInt8(i)
        }
        var j = 0
        for (i in 0..256) {
            j = (j + Int64(cipher.state[i]) + Int64(key[i % len])) % 256
            var t = cipher.state[i]
            cipher.state[i] = cipher.state[j]
            cipher.state[j] = t
        }
        return cipher
    }

    @overflowWrapping
    public func generateStream(out: Array<UInt8>) {
        var i = 0
        var j = 0

        for (idx in 0..out.size) {
            i = (i + 1)
            j = (j + Int64(state[i])) % 256
            var t = state[i]
            state[i] = state[j]
            state[j] = t
            out[idx] = state[(Int64(state[i] + state[j])) % 256]
        }
    }
}
