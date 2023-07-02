package driver

from std import io.*
from std import time.*
from std import format.*

public class Stmt <: Statement {
    let stDesc: StmtDescription
    let cn: PgConn

    var closed = false

    public init(stDesc: StmtDescription, cn: PgConn) {
        this.stDesc = stDesc
        this.cn = cn
    }

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return closed
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {
        if (closed) {
            return
        }
        closed = true
        cn.closeStmt(stDesc.name)
    }

    public func setOption(key: String, value: String): Unit {}

    /*
     * 预执行 sql 语句中，占位的参数个数
     */
    public prop parameterCount: Int64 {
        get() {
            return 0
        }
    }

    public func update(params: Array<SqlDbType>): UpdateResult {
        let values = ArrayList<BindParameter>()
        for (p in params) {
            values.append(bindParams(p))
        }
        let rr = cn.execPrepared(stDesc, values.toArray())
        let (cmdtag, err) = rr.close()
        if (err != "") {
            throw SqlException(err)
        }
        var lastInsertId = 0
        if (rr.values.size == 1) {
            let df = rr.values[0]
            lastInsertId = Int64.tryParse(String.fromUtf8(df.val)) ?? 0
        }
        var ra = RowsAffected(rr.rows(), lastInsertId)
        return ra
    }

    public func query(params: Array<SqlDbType>): QueryResult {
        let values = ArrayList<BindParameter>()
        for (p in params) {
            values.append(bindParams(p))
        }
        let rr = cn.execPrepared(stDesc, values.toArray())
        var qa = Rows(rr)
        return qa
    }

    func bindParams(param: SqlDbType): BindParameter {
        match (param) {
            case p: SqlNullableDbType => bindNullableParams(p)
            case p: SqlChar => bindValue(p.value)
            case p: SqlVarchar => bindValue(p.value)
            case p: SqlBinary => bindValue(p.value)
            case p: SqlVarBinary => bindValue(p.value)
            case p: SqlBlob => bindValue(p.value)
            case p: SqlClob => bindValue(p.value)
            case p: SqlBool => bindValue(p.value)
            case p: SqlByte => bindValue(p.value)
            case p: SqlSmallInt => bindValue(p.value)
            case p: SqlIntger => bindValue(p.value)
            case p: SqlBigInt => bindValue(p.value)
            case p: SqlReal => bindValue(p.value)
            case p: SqlDouble => bindValue(p.value)
            case p: SqlDate => bindValue(p.value)
            case p: SqlTime => bindValue(p.value)
            case p: SqlTimeTz => bindValue(p.value)
            case p: SqlTimestamp => bindValue(p.value)
            case p: SqlInterval => bindValue(p.value)
            case _ => throw SqlException("not supported type ${param.name}")
        }
    }

    func bindNullableParams(param: SqlNullableDbType): BindParameter {
        match (param) {
            case p: SqlNullableChar =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableVarchar =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableBinary =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableVarBinary =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableBlob =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableClob =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableBool =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableByte =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableSmallInt =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableIntger =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableBigInt =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableReal =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableDouble =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableDate =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableTime =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableTimeTz =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableTimestamp =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case p: SqlNullableInterval =>
                match (p.value) {
                    case Some(v) => return bindValue(v)
                    case None => ()
                }
            case _ => throw SqlException("not supported type ${param.name}")
        }

        return BindParameter(-1, [])
    }

    func bindValue(value: Any): BindParameter {
        match (value) {
            case v: Bool =>
                let val: Array<UInt8>
                if (v) {
                    val = b"true"
                } else {
                    val = b"false"
                }
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Int8 =>
                let len: Int32 = 1
                return BindParameter(len, [UInt8(v)])
            case v: Int16 =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Int32 =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Int64 =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Float32 =>
                let val = Float32Bits(v).to_be_bytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Float64 =>
                let val = Float64Bits(v).to_be_bytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: String =>
                let val = v.toUtf8Array()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Array<Byte> =>
                let val = v
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: DateTime =>
                let msecSinceUnixEpoch: Int64 = v.toUnixTimeStamp().toSeconds() * 1000000 +
                    v.toUnixTimeStamp().toNanoseconds() / 1000
                let msecSinceY2K: Int64 = msecSinceUnixEpoch - 946684800 * 1000000
                return BindParameter(8, msecSinceY2K.to_be_bytes())
            case _ => throw SqlException("not supported type")
        }
    }
}
