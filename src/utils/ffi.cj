package opengauss.utils

@When[os == "Windows"]
foreign func _byteswap_ushort(val: UInt16): UInt16

@When[os == "Windows"]
foreign func _byteswap_ulong(val: UInt32): UInt32

@When[os == "Windows"]
foreign func _byteswap_uint64(val: UInt64): UInt64

@When[os == "Windows"]
public func bswap16(val: UInt16): UInt16 {
    return unsafe { _byteswap_ushort(val) }
}

@When[os == "Windows"]
public func bswap32(val: UInt32): UInt32 {
    return unsafe { _byteswap_ulong(val) }
}

@When[os == "Windows"]
public func bswap64(val: UInt64): UInt64 {
    return unsafe { _byteswap_uint64(val) }
}

@When[os != "Windows"]
public func bswap16(x: UInt16): UInt16 {
    return x << 8 | x >> 8
}

@When[os != "Windows"]
public func bswap32(x: UInt32): UInt32 {
    return x >> 24 | x >> 8 & 0xff00 | x << 8 & 0xff0000 | x << 24
}

@When[os != "Windows"]
public func bswap64(x: UInt64): UInt64 {
    return ((((x) & 0xff00000000000000u64) >> 56) | (((x) & 0x00ff000000000000u64) >> 40) | (((x) & 0x0000ff0000000000u64) >>
        24) | (((x) & 0x000000ff00000000u64) >> 8) | (((x) & 0x00000000ff000000u64) << 8) | (((x) & 0x0000000000ff0000u64) <<
        24) | (((x) & 0x000000000000ff00u64) << 40) | (((x) & 0x00000000000000ffu64) << 56))
}
