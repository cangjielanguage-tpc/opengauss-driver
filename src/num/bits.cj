package num

public func Float16Bits(f: Float16): UInt16 {
    let mem = CString("12")
    let pf = CPointer<Float16>(mem.getChars())
    unsafe { pf.write(f) }
    let pui = CPointer<UInt16>(pf)
    return unsafe { pui.read() }
}

public func Float32Bits(f: Float32): UInt32 {
    let mem = CString("1234")
    let pf = CPointer<Float32>(mem.getChars())
    unsafe { pf.write(f) }
    let pui = CPointer<UInt32>(pf)
    return unsafe { pui.read() }
}

public func Float64Bits(f: Float64): UInt64 {
    let mem = CString("12345678")
    let pf = CPointer<Float64>(mem.getChars())
    unsafe { pf.write(f) }
    let pui = CPointer<UInt64>(pf)
    return unsafe { pui.read() }
}

public func Float16FromBits(n: UInt16) {
    let mem = CString("12")
    let pui = CPointer<UInt16>(mem.getChars())
    unsafe { pui.write(n) }
    let pf = CPointer<Float16>(pui)
    return unsafe { pf.read() }
}

public func Float32FromBits(n: UInt32) {
    let mem = CString("1234")
    let pui = CPointer<UInt32>(mem.getChars())
    unsafe { pui.write(n) }
    let pf = CPointer<Float32>(pui)
    return unsafe { pf.read() }
}

public func Float64FromBits(n: UInt64) {
    let mem = CString("12345678")
    let pui = CPointer<UInt64>(mem.getChars())
    unsafe { pui.write(n) }
    let pf = CPointer<Float64>(pui)
    return unsafe { pf.read() }
}
