package subtle

public func constantTimeCompare(x: Array<Byte>, y: Array<Byte>): Int64 {
    if (x.size != y.size) {
        return 0
    }
    var v: Byte = 0
    for (i in 0..x.size) {
        v |= x[i] ^ y[i]
    }
    return constantTimeByteEq(v, 0)
}

@OverflowWrapping
public func constantTimeByteEq(x: UInt8, y: UInt8): Int64 {
    return Int64((UInt32(x ^ y) - 1) >> 31)
}
