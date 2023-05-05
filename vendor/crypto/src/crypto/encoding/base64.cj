package crypto.encoding

from std import io.*
from std import collection.*

/**
 * Base64 编解码
 * 算法参考文档： https://datatracker.ietf.org/doc/html/rfc4648
 */
public class Base64 {
    static let charset: Array<Char> = [
        'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
        'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
        'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm',
        'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
        '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '+', '/'
    ]
    static let m1 = 63 << 18
    static let m2 = 63 << 12
    static let m3 = 63 << 6

    /**
     * 编码
     */
    static public func encode(v: Array<UInt8>): String {
        var res: StringBuilder = StringBuilder("")
        var d: Int64 = 0
        var a: Int64 = 0
        var len = v.size
        while (len > 2) {
            d = (Int64(v[a]) << 16) | (Int64(v[a + 1]) << 8) | Int64(v[a + 2])
            a += 3
            
            res.append(charset[(d & m1) >> 18])
            res.append(charset[(d & m2) >> 12])
            res.append(charset[(d & m3) >> 6])
            res.append(charset[(d & 63)])
            len -= 3
        }

        if (len == 2) {
            d = (Int64(v[a]) << 16) | (Int64(v[a + 1]) << 8)
            a += 2
            res.append(charset[(d & m1) >> 18])
            res.append(charset[(d & m2) >> 12])
            res.append(charset[(d & m3) >> 6])
            res.append('=')
            0
        } else if (len == 1) {
            d = Int64(v[a]) << 16
            a += 1
            res.append(charset[(d & m1) >> 18])
            res.append(charset[(d & m2) >> 12])
            res.append("==")
            0
        } else {
            0
        }
      
        return res.toString().substring(0)        
    }

    static func findIndex(val: UInt8): UInt32 {
        if (UInt32('A') <= UInt32(val) && UInt32(val) <= UInt32('Z')) {
            return UInt32(val) - UInt32('A')
        }
        if (UInt32('a') <= UInt32(val) && UInt32(val) <= UInt32('z')) {
            return UInt32(val) - UInt32('a') + 26
        }
        if (UInt32('0') <= UInt32(val) && UInt32(val) <= UInt32('9')) {
            return UInt32(val) - UInt32('0') + 52
        }
        if (UInt32('+') == UInt32(val)) {
            return 62
        }
        if (UInt32('/') == UInt32(val)) {
            return 63
        }
        return 0
    }

    /**
     * 解码
     */
    static public func decodeString(source: Array<UInt8>): String {
        let sink = decode(source)
        let arr = Array<UInt8>(sink)
        return String.fromUtf8(arr)
    }

    /**
     * 解码
     */
    static func decode(source: Array<UInt8>): ArrayList<UInt8> {
        var sink = ArrayList<UInt8>()
        if (source.size % 4 != 0) {
            return sink
        }
        var i = 0
        while (i < source.size) {
            var b1 = source[i]
            i += 1
            var b2 = source[i]
            i += 1
            var b3 = source[i]
            i += 1
            var b4 = source[i]
            i += 1

            var i1 = findIndex(b1)
            var i2 = findIndex(b2)
            var acc: UInt8 = UInt8(i1 << 2)
            acc = acc | UInt8(i2 >> 4)

            sink.append(acc)

            if (UInt32(b3) != UInt32('=')) {
                var i3 = findIndex(b3)

                acc = UInt8(i2 & 0xF) << 4
                acc = acc | UInt8(i3 >> 2)

                sink.append(acc)

                if (UInt32(b4) != UInt32('=')) {
                    var i4 = findIndex(b4)

                    acc = UInt8(i3 & 0x3) << 6
                    acc = acc | UInt8(i4)

                    sink.append(acc)
                }
            }
        }

        return sink
    }
}
