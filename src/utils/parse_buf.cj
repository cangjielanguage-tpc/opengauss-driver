package utils

public struct ParseBuf {
    let data: Array<Byte>
    var pos = 0
    let cap: Int64

    public init(data: Array<Byte>) {
        this.data = data
        this.cap = data.size
    }

    public mut func eat(n: Int64): Unit {
        pos += n
    }

    public mut func parse<T>(): T where T <: BigEndianExt<T> & SizeOfExt<T> {
        let v = T.fromBeBytes(data[pos..])
        pos += v.sizeOf()
        return v
    }

    public mut func parse(n: Int64): Array<Byte> {
        let v = data[pos..pos + n]
        pos += n
        return v
    }

    public mut func parseEOFStr(): String {
        let len = this.cap - this.pos
        pos += len
        return String.fromUtf8(parse(Int64(len)))
    }

    public func remaining(): Int64 {
        return cap - pos
    }
}
