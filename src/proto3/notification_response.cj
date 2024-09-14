package opengauss.proto3

public struct NotificationResponse <: BackendMessage & Serializable<NotificationResponse> {
    var kind = b'A'
    var len: Int32 = 0
    var processID: Int32 = 0
    var channelName = ""
    var payload: String = ""

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)
        this.processID = buf.getInt32()
        this.channelName = buf.getNTString()
        this.payload = buf.getNTString()
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        buf.add(processID)
        buf.add(channelName)
        buf.add(0u8)
        buf.add(payload)
        buf.add(0u8)
        var arr = Array<UInt8>(buf.getBuf())
        UInt32(arr.size - 1).toBeBytes(arr[1..5])
        return arr
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Byte>("kind", kind)).add(field<Int32>("len", len)).add(
            field<Int32>("processID", processID)
        ).add(field<String>("channelName", channelName)).add(
            field<String>("payload", payload)
        )
    }

    public static func deserialize(dm: DataModel): NotificationResponse {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = NotificationResponse()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))
        result.processID = Int32.deserialize(dms.get("processID"))
        result.channelName = String.deserialize(dms.get("channelName"))
        result.payload = String.deserialize(dms.get("payload"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
