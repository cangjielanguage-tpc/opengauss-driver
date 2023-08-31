package num

public interface BytesExtension<T> {
    func swap_bytes(): T
    func to_le_bytes(): Array<UInt8>
    func to_be_bytes(): Array<UInt8>
    static func from_be(b: Array<UInt8>): T
    static func from_le(b: Array<UInt8>): T
}

extend UInt64 <: BytesExtension<UInt64> {
    @OverflowWrapping
    public func to_le_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(8, item: 0)
        for (i in 0..8) {
            dst[i] = UInt8((this >> 8 * (i)) & 0xFF)
        }
        return dst
    }

    @OverflowWrapping
    public func to_be_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(8, item: 0)
        for (i in 0..8) {
            dst[i] = UInt8((this >> 8 * (7 - i)) & 0xFF)
        }
        return dst
    }
    public func swap_bytes(): UInt64 {
        return from_le(to_be_bytes())
    }
    public static func from_be(b: Array<UInt8>): UInt64 {
        return UInt64(b[7]) | UInt64(b[6]) << 8 | UInt64(b[5]) << 16 | UInt64(b[4]) << 24 | UInt64(b[3]) << 32 | UInt64(b[2]) <<
            40 | UInt64(b[1]) << 48 | UInt64(b[0]) << 56
    }
    public static func from_le(b: Array<UInt8>): UInt64 {
        return UInt64(b[0]) | UInt64(b[1]) << 8 | UInt64(b[2]) << 16 | UInt64(b[3]) << 24 | UInt64(b[4]) << 32 | UInt64(b[5]) <<
            40 | UInt64(b[6]) << 48 | UInt64(b[7]) << 56
    }
}

extend Int64 <: BytesExtension<Int64> {
    public func to_le_bytes(): Array<UInt8> {
        return UInt64(this).to_le_bytes()
    }
    public func to_be_bytes(): Array<UInt8> {
        return UInt64(this).to_be_bytes()
    }

    @OverflowWrapping
    public func swap_bytes(): Int64 {
        var reversed = UInt64(this).swap_bytes()
        return Int64(reversed)
    }

    @OverflowWrapping
    public static func from_be(b: Array<UInt8>): Int64 {
        return Int64(UInt64.from_be(b))
    }

    @OverflowWrapping
    public static func from_le(b: Array<UInt8>): Int64 {
        return Int64(UInt64.from_le(b))
    }
}

extend UInt32 <: BytesExtension<UInt32> {
    @OverflowWrapping
    public func to_le_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(4, item: 0)
        dst[0] = UInt8(this)
        dst[1] = UInt8(this >> 8)
        dst[2] = UInt8(this >> 16)
        dst[3] = UInt8(this >> 24)
        return dst
    }

    @OverflowWrapping
    public func to_be_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(4, item: 0)
        dst[0] = UInt8(this >> 24)
        dst[1] = UInt8(this >> 16)
        dst[2] = UInt8(this >> 8)
        dst[3] = UInt8(this)
        return dst
    }
    public func swap_bytes(): UInt32 {
        var reversed = this << 24 & 0xff000000 | this << 8 & 0xff0000 | this >> 8 & 0xff00 | this >> 24 & 0xff
        return reversed
    }
    public static func from_be(b: Array<UInt8>): UInt32 {
        return UInt32(b[3]) | UInt32(b[2]) << 8 | UInt32(b[1]) << 16 | UInt32(b[0]) << 24
    }
    public static func from_le(b: Array<UInt8>): UInt32 {
        return UInt32(b[0]) | UInt32(b[1]) << 8 | UInt32(b[2]) << 16 | UInt32(b[3]) << 24
    }
}

extend Int32 <: BytesExtension<Int32> {
    @OverflowWrapping
    public func to_le_bytes(): Array<UInt8> {
        return UInt32(this).to_le_bytes()
    }

    @OverflowWrapping
    public func to_be_bytes(): Array<UInt8> {
        return UInt32(this).to_be_bytes()
    }

    @OverflowWrapping
    public func swap_bytes(): Int32 {
        var reversed = UInt32(this).swap_bytes()
        return Int32(reversed)
    }

    @OverflowWrapping
    public static func from_be(b: Array<UInt8>): Int32 {
        return Int32(UInt32.from_be(b))
    }

    @OverflowWrapping
    public static func from_le(b: Array<UInt8>): Int32 {
        return Int32(UInt32.from_le(b))
    }
}

extend UInt16 <: BytesExtension<UInt16> {
    @OverflowWrapping
    public func to_le_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(2, item: 0)
        dst[0] = UInt8(this)
        dst[1] = UInt8(this >> 8)
        return dst
    }

    @OverflowWrapping
    public func to_be_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(2, item: 0)
        dst[0] = UInt8(this >> 8)
        dst[1] = UInt8(this)
        return dst
    }
    public func swap_bytes(): UInt16 {
        var reversed = this >> 8 & 0xff | this << 8 & 0xff00
        return reversed
    }
    public static func from_be(b: Array<UInt8>): UInt16 {
        return UInt16(b[1]) | UInt16(b[0]) << 8
    }
    public static func from_le(b: Array<UInt8>): UInt16 {
        return UInt16(b[0]) | UInt16(b[1]) << 8
    }
}

extend Int16 <: BytesExtension<Int16> {
    public func to_le_bytes(): Array<UInt8> {
        return UInt16(this).to_le_bytes()
    }
    public func to_be_bytes(): Array<UInt8> {
        return UInt16(this).to_be_bytes()
    }

    @OverflowWrapping
    public func swap_bytes(): Int16 {
        var reversed = UInt16(this).swap_bytes()
        return Int16(reversed)
    }

    @OverflowWrapping
    public static func from_be(b: Array<UInt8>): Int16 {
        return Int16(UInt16.from_be(b))
    }

    @OverflowWrapping
    public static func from_le(b: Array<UInt8>): Int16 {
        return Int16(UInt16.from_le(b))
    }
}
