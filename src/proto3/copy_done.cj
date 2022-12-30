package proto3

public struct CopyDone <: BackendMessage & FrontendMessage & Serializable<CopyDone> {
    var kind = b'c'
    var len: Int32 = 4

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        var arr = Array<UInt8>(buf.getBuf())
        return arr
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Byte>("kind", kind)).add(field<Int32>("len", len))
    }

    public static func deserialize(dm: DataModel): CopyDone {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = CopyDone()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
