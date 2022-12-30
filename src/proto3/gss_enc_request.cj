package proto3

public struct GSSENCRequest <: FrontendMessage & Serializable<GSSENCRequest> {
    var len: Int32 = 8
    var reqCode: Int32 = 80877104

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)

        this.reqCode = buf.getInt32()
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(len)
        buf.add(reqCode)
        var arr = Array<UInt8>(buf.getBuf())
        return arr
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Int32>("len", len)).add(field<Int32>("reqCode", reqCode))
    }

    public static func deserialize(dm: DataModel): GSSENCRequest {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = GSSENCRequest()
        result.len = Int32.deserialize(dms.get("len"))
        result.reqCode = Int32.deserialize(dms.get("reqCode"))

        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
