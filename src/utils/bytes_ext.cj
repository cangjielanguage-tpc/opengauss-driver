package utils

from std import collection.{ArrayList}
from std import io.{indexOf}

public func startWith(s: Array<Byte>, prefix: Array<Byte>): Bool {
    return (s.size >= prefix.size) && (s[0..prefix.size] == prefix)
}

public interface SizeOfExt<T> {
    func sizeOf(): Int64
}

public interface SwapEndianExt<T> {
    func swapBytes(): T
}

public interface BigEndianExt<T> {
    func toBeBytes(buffer: Array<Byte>): Int64
    static func fromBeBytes(b: Array<UInt8>): T
}

public interface LitterEndianExt<T> {
    func toLeBytes(buffer: Array<Byte>): Int64
    static func fromBeLytes(b: Array<UInt8>): T
}

public interface BytesExtension<T> <: BigEndianExt<T> & LitterEndianExt<T> & SwapEndianExt<T> & SizeOfExt<T> {}

extend UInt64 <: BytesExtension<UInt64> {
    public func sizeOf(): Int64 {
        8
    }

    @OverflowWrapping
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        for (i in 0..8) {
            buffer[i] = UInt8((this >> 8 * (i)) & 0xFF)
        }
        return 8
    }

    @OverflowWrapping
    public func toBeBytes(buffer: Array<Byte>): Int64 {
        for (i in 0..8) {
            buffer[i] = UInt8((this >> 8 * (7 - i)) & 0xFF)
        }
        return 8
    }
    public func swapBytes(): UInt64 {
        return bswap64(this)
    }
    public static func fromBeBytes(b: Array<UInt8>): UInt64 {
        return UInt64(b[7]) | UInt64(b[6]) << 8 | UInt64(b[5]) << 16 | UInt64(b[4]) << 24 | UInt64(b[3]) << 32 |
            UInt64(b[2]) << 40 | UInt64(b[1]) << 48 | UInt64(b[0]) << 56
    }
    public static func fromBeLytes(b: Array<UInt8>): UInt64 {
        return UInt64(b[0]) | UInt64(b[1]) << 8 | UInt64(b[2]) << 16 | UInt64(b[3]) << 24 | UInt64(b[4]) << 32 |
            UInt64(b[5]) << 40 | UInt64(b[6]) << 48 | UInt64(b[7]) << 56
    }
}

extend Int64 <: BytesExtension<Int64> {
    public func sizeOf(): Int64 {
        8
    }
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        return UInt64(this).toLeBytes()
    }
    public func toBeBytes(buffer: Array<Byte>): Int64 {
        return UInt64(this).toBeBytes()
    }

    @OverflowWrapping
    public func swapBytes(): Int64 {
        var reversed = UInt64(this).swapBytes()
        return Int64(reversed)
    }

    @OverflowWrapping
    public static func fromBeBytes(b: Array<UInt8>): Int64 {
        return Int64(UInt64.fromBeBytes(b))
    }

    @OverflowWrapping
    public static func fromBeLytes(b: Array<UInt8>): Int64 {
        return Int64(UInt64.fromBeLytes(b))
    }
}

extend UInt32 <: BytesExtension<UInt32> {
    public func sizeOf(): Int64 {
        4
    }

    @OverflowWrapping
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        buffer[0] = UInt8(this)
        buffer[1] = UInt8(this >> 8)
        buffer[2] = UInt8(this >> 16)
        buffer[3] = UInt8(this >> 24)
        return 4
    }

    @OverflowWrapping
    public func toBeBytes(buffer: Array<Byte>): Int64 {
        buffer[0] = UInt8(this >> 24)
        buffer[1] = UInt8(this >> 16)
        buffer[2] = UInt8(this >> 8)
        buffer[3] = UInt8(this)
        return 4
    }
    public func swapBytes(): UInt32 {
        return bswap32(this)
    }
    public static func fromBeBytes(b: Array<UInt8>): UInt32 {
        return UInt32(b[3]) | UInt32(b[2]) << 8 | UInt32(b[1]) << 16 | UInt32(b[0]) << 24
    }
    public static func fromBeLytes(b: Array<UInt8>): UInt32 {
        return UInt32(b[0]) | UInt32(b[1]) << 8 | UInt32(b[2]) << 16 | UInt32(b[3]) << 24
    }
}

extend Int32 <: BytesExtension<Int32> {
    public func sizeOf(): Int64 {
        4
    }

    @OverflowWrapping
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        return UInt32(this).toLeBytes()
    }

    @OverflowWrapping
    public func toBeBytes(buffer: Array<Byte>): Int64 {
        return UInt32(this).toBeBytes()
    }

    @OverflowWrapping
    public func swapBytes(): Int32 {
        var reversed = UInt32(this).swapBytes()
        return Int32(reversed)
    }

    @OverflowWrapping
    public static func fromBeBytes(b: Array<UInt8>): Int32 {
        return Int32(UInt32.fromBeBytes(b))
    }

    @OverflowWrapping
    public static func fromBeLytes(b: Array<UInt8>): Int32 {
        return Int32(UInt32.fromBeLytes(b))
    }
}

extend UInt16 <: BytesExtension<UInt16> {
    public func sizeOf(): Int64 {
        2
    }

    @OverflowWrapping
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        buffer[0] = UInt8(this)
        buffer[1] = UInt8(this >> 8)
        return 2
    }

    @OverflowWrapping
    public func toBeBytes(buffer: Array<Byte>): Int64 {
        buffer[0] = UInt8(this >> 8)
        buffer[1] = UInt8(this)
        return 2
    }
    public func swapBytes(): UInt16 {
        return bswap16(this)
    }
    public static func fromBeBytes(b: Array<UInt8>): UInt16 {
        return UInt16(b[1]) | UInt16(b[0]) << 8
    }
    public static func fromBeLytes(b: Array<UInt8>): UInt16 {
        return UInt16(b[0]) | UInt16(b[1]) << 8
    }
}

extend Int16 <: BytesExtension<Int16> {
    public func sizeOf(): Int64 {
        2
    }
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        return UInt16(this).toLeBytes()
    }
    public func toBeBytes(buffer: Array<Byte>): Int64 {
        return UInt16(this).toBeBytes()
    }

    @OverflowWrapping
    public func swapBytes(): Int16 {
        var reversed = UInt16(this).swapBytes()
        return Int16(reversed)
    }

    @OverflowWrapping
    public static func fromBeBytes(b: Array<UInt8>): Int16 {
        return Int16(UInt16.fromBeBytes(b))
    }

    @OverflowWrapping
    public static func fromBeLytes(b: Array<UInt8>): Int16 {
        return Int16(UInt16.fromBeLytes(b))
    }
}

extend Int8 <: BytesExtension<Int8> {
    public func sizeOf(): Int64 {
        1
    }
    public func swapBytes(): Int8 {
        this
    }
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        buffer[0] = UInt8(this)
        return 1
    }
    public func toBeBytes(buffer: Array<Byte>): Int64 {
        buffer[0] = UInt8(this)
        return 1
    }
    public static func fromBeBytes(b: Array<UInt8>): Int8 {
        Int8(b[0])
    }
    public static func fromBeLytes(b: Array<UInt8>): Int8 {
        Int8(b[0])
    }
}

extend UInt8 <: BytesExtension<UInt8> {
    public func sizeOf(): Int64 {
        1
    }
    public func swapBytes(): UInt8 {
        this
    }
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        buffer[0] = this
        return 1
    }
    public func toBeBytes(buffer: Array<Byte>): Int64 {
        buffer[0] = this
        return 1
    }
    public static func fromBeBytes(b: Array<UInt8>): UInt8 {
        b[0]
    }
    public static func fromBeLytes(b: Array<UInt8>): UInt8 {
        b[0]
    }
}

extend Float64 <: BigEndianExt<Float64> & LitterEndianExt<Float64> & SizeOfExt<Float64> {
    public func sizeOf(): Int64 {
        Int64(sizeOf<Float64>())
    }

    public func toBeBytes(buffer: Array<Byte>): Int64 {
        let mem = unsafe { acquireArrayRawData(buffer) }
        let pf = CPointer<Float64>(mem.pointer)
        let pui = CPointer<UInt64>(mem.pointer)
        unsafe {
            pf.write(this)
            let ui = bswap64(pui.read())
            pui.write(ui)
        }
        unsafe { releaseArrayRawData(mem) }
        return 8
    }

    public static func fromBeBytes(b: Array<UInt8>): Float64 {
        let mem = unsafe { acquireArrayRawData(b) }
        let pf = CPointer<Float64>(mem.pointer)
        let pui = CPointer<UInt64>(mem.pointer)
        unsafe {
            let ui = bswap64(pui.read())
            pui.write(ui)
            let f = pf.read()
            releaseArrayRawData(mem)
            return f
        }
    }

    @OverflowWrapping
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        let mem = unsafe { acquireArrayRawData(buffer) }
        let pf = CPointer<Float64>(mem.pointer)
        unsafe { pf.write(this) }
        unsafe { releaseArrayRawData(mem) }
        return 8
    }

    public static func fromBeLytes(b: Array<UInt8>): Float64 {
        let mem = unsafe { acquireArrayRawData(b) }
        let pf = CPointer<Float64>(mem.pointer)
        unsafe {
            let f = pf.read()
            releaseArrayRawData(mem)
            return f
        }
    }
}

extend Float32 <: BigEndianExt<Float32> & LitterEndianExt<Float32> & SizeOfExt<Float32> {
    public func sizeOf(): Int64 {
        Int64(sizeOf<Float32>())
    }

    public func toBeBytes(buffer: Array<Byte>): Int64 {
        let mem = unsafe { acquireArrayRawData(buffer) }
        let pf = CPointer<Float32>(mem.pointer)
        let pui = CPointer<UInt32>(mem.pointer)
        unsafe {
            pf.write(this)
            let ui = bswap32(pui.read())
            pui.write(ui)
        }
        unsafe { releaseArrayRawData(mem) }
        return 4
    }

    public static func fromBeBytes(b: Array<UInt8>): Float32 {
        let mem = unsafe { acquireArrayRawData(b) }
        let pf = CPointer<Float32>(mem.pointer)
        let pui = CPointer<UInt32>(mem.pointer)
        unsafe {
            let ui = bswap32(pui.read())
            pui.write(ui)
            let f = pf.read()
            releaseArrayRawData(mem)
            return f
        }
    }

    @OverflowWrapping
    public func toLeBytes(buffer: Array<Byte>): Int64 {
        let mem = unsafe { acquireArrayRawData(buffer) }
        let pf = CPointer<Float32>(mem.pointer)
        unsafe { pf.write(this) }
        unsafe { releaseArrayRawData(mem) }
        return 4
    }

    public static func fromBeLytes(b: Array<UInt8>): Float32 {
        let mem = unsafe { acquireArrayRawData(b) }
        let pf = CPointer<Float32>(mem.pointer)
        unsafe {
            let f = pf.read()
            releaseArrayRawData(mem)
            return f
        }
    }
}
