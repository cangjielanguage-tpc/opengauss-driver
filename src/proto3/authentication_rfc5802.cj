package proto3

from encoding import hex.toHexString

public struct AuthenticationRFC5802 <: AuthenticationMessage & Serializable<AuthenticationMD5Password> {
    var kind = b'R'
    var len: Int32 = 12
    var code = AuthCode.SHA256
    public var pwdMethod = 0i32
    public var rnd64 = Array<Byte>(64, item: 0)
    public var token = Array<Byte>(8, item: 0)
    public var iterstep = 0i32
    public var data = Array<Byte>(4, item: 0)

    public init() {}

    public init(kind: Char, data: Array<Byte>) {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)
        this.pwdMethod = buf.getInt32()
        if (pwdMethod == 0 || pwdMethod == 2) {
            buf.get(this.rnd64, 0, 64)
            buf.get(this.token, 0, 8)
            this.iterstep = buf.getInt32()
        } else { // if (pwdMethod == 1) 
            buf.get(this.data, 0, 4)
        }
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        buf.add(code.value())
        buf.add(pwdMethod)
        if (pwdMethod == 0 || pwdMethod == 2) {
            buf.add(rnd64)
            buf.add(token)
            buf.add(iterstep)
        }
        else {
            buf.add(this.data)
        }
        var arr = Array<UInt8>(buf.getBuf())
        return arr
    }

    public func serialize(): DataModel {
        return 
            DataModelStruct().add(field<Byte>("kind", kind)).add(field<Int32>("len", len))
            .add(field<Int32>("code", code.value()))
            .add(field<Int32>("pwdMethod", pwdMethod))
            .add(field<String>("rnd64", hex.toHexString(rnd64)))
            .add(field<String>("token", hex.toHexString(token)))
            .add(field<Int32>("iterstep", iterstep))
            .add(field<String>("data", hex.toHexString(data)))
    }

    public static func deserialize(dm: DataModel): AuthenticationMD5Password {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = AuthenticationMD5Password()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))
        result.code = AuthCode.of(Int32.deserialize(dms.get("code")))
        result.data = Array<Byte>.deserialize(dms.get("data"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
