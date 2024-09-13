package proto3

public struct CopyFail <: FrontendMessage & Serializable<CopyFail> {
    var kind = b'f'
    var len: Int32 = 0
    var errorMsg: String = ""

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)

        this.errorMsg = buf.getNTString()
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        buf.add(errorMsg)
        buf.add(0u8)
        var arr = Array<UInt8>(buf.getBuf())
        UInt32(arr.size - 1).toBeBytes(arr[1..5])
        return arr
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Byte>("kind", kind)).add(field<Int32>("len", len)).add(
            field<String>("errorMsg", errorMsg)
        )
    }

    public static func deserialize(dm: DataModel): CopyFail {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = CopyFail()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))
        result.errorMsg = String.deserialize(dms.get("errorMsg"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
