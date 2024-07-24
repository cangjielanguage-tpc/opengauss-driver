/**
 * Copyright (c) [2022] Huawei Technologies Co., Ltd.
 * [opengauss-driver] is licensed under Mulan PSL v2.
 * You can use this software according to the terms and conditions of the Mulan PSL v2. 
 * You may obtain a copy of Mulan PSL v2 at:
 *            http://license.coscl.org.cn/MulanPSL2 
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, 
 * WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, 
 * INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.  
 * See the Mulan PSL v2 for more details. 
 */
package opengauss.driver

import std.binary.*
internal import std.io.*
internal import std.time.*
internal import std.format.*
internal import opengauss.utils.{BytesExtension}

public class Stmt <: Statement {
    let stDesc: StmtDescription
    let cn: PgConn

    let closed = AtomicBool(false)

    public init(stDesc: StmtDescription, cn: PgConn) {
        this.stDesc = stDesc
        this.cn = cn
    }

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return closed.load()
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {
        if (isClosed()) {
            return
        }
        closed.store(true)
        cn.closeStmt(stDesc.name)
    }

    public func setOption(key: String, value: String): Unit {}

    /*
     * 预执行 sql 语句中，占位的参数个数
     */
    public prop parameterColumnInfos: Array<ColumnInfo> {
        get() {
            let cis = ArrayList<ColumnInfo>(stDesc.paramOIDs.size)
            for (oid in stDesc.paramOIDs) {
                var ci = PGColumn()
                ci._typename = oid2typename(oid)
                cis.append(ci)
            }
            return cis.toArray()
        }
    }

    public func update(params: Array<SqlDbType>): UpdateResult {
        let values = ArrayList<BindParameter>()
        for (i in 0..params.size) {
            let p = params[i]
            let oid = stDesc.paramOIDs[i]
            values.append(bindParams(p, oid))
        }
        let rr = cn.execPrepared(stDesc, values.toArray())
        let (cmdtag, err) = rr.close()
        if (err != "") {
            throw SqlException(err)
        }
        var lastInsertId = 0
        if (rr.values.size == 1) {
            let df = rr.values[0]
            if (rr.columns[0].fmtCode == 0) {
                lastInsertId = Int64.tryParse(String.fromUtf8(df.val)) ?? 0
            } else {
                lastInsertId = match (rr.columns[0].datatypeOid) {
                    case 23 => // int4
                        Int64(Int32.readBigEndian(df.val))
                    case _ => 0
                }
            }
        }
        var ra = RowsAffected(rr.rows(), lastInsertId)
        return ra
    }

    public func query(params: Array<SqlDbType>): QueryResult {
        let values = ArrayList<BindParameter>()
        for (i in 0..params.size) {
            let p = params[i]
            let oid = stDesc.paramOIDs[i]
            values.append(bindParams(p, oid))
        }
        let rr = cn.execPrepared(stDesc, values.toArray())
        var qa = Rows(rr)
        return qa
    }

    func bindParams(param: SqlDbType, oid: Int32): BindParameter {
        match (param) {
            case p: SqlNullableDbType => bindNullableParams(p, oid)
            case p: SqlChar => bindValue(p.value, oid)
            case p: SqlVarchar => bindValue(p.value, oid)
            case p: SqlBinary => bindValue(p.value, oid)
            case p: SqlVarBinary => bindValue(p.value, oid)
            case p: SqlBlob => bindValue(p.value, oid)
            case p: SqlClob => bindValue(p.value, oid)
            case p: SqlBool => bindValue(p.value, oid)
            case p: SqlByte => bindValue(p.value, oid)
            case p: SqlSmallInt => bindValue(p.value, oid)
            case p: SqlInteger => bindValue(p.value, oid)
            case p: SqlBigInt => bindValue(p.value, oid)
            case p: SqlReal => bindValue(p.value, oid)
            case p: SqlDouble => bindValue(p.value, oid)
            case p: SqlDate => bindValue(p.value, oid)
            case p: SqlTime => bindValue(p.value, oid)
            case p: SqlTimeTz => bindValue(p.value, oid)
            case p: SqlTimestamp => bindValue(p.value, oid)
            case p: SqlInterval => bindValue(p.value, oid)
            case _ => throw SqlException("not supported type ${param.name}")
        }
    }

    func bindNullableParams(param: SqlNullableDbType, oid: Int32): BindParameter {
        match (param) {
            case p: SqlNullableChar =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableVarchar =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableBinary =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableVarBinary =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableBlob =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableClob =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableBool =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableByte =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableSmallInt =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableInteger =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableBigInt =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableReal =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableDouble =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableDate =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableTime =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableTimeTz =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableTimestamp =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case p: SqlNullableInterval =>
                match (p.value) {
                    case Some(v) => return bindValue(v, oid)
                    case None => ()
                }
            case _ => throw SqlException("not supported type ${param.name}")
        }

        return BindParameter(-1, [])
    }

    func bindValue(value: Any, oid: Int32): BindParameter {
        match (value) {
            case v: Bool =>
                let val: UInt8
                if (v) {
                    val = 1
                } else {
                    val = 0
                }
                let len: Int32 = 1
                return BindParameter(len, val)
            case v: Int8 =>
                let len: Int32 = 1
                return BindParameter(len, [UInt8(v)])
            case v: Int16 =>
                let val = v.toBeBytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Int32 =>
                let val = v.toBeBytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Int64 =>
                let val = v.toBeBytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Float32 =>
                let val = v.toBits().toBeBytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Float64 =>
                let val = v.toBits().toBeBytes()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: String =>
                let val = v.toArray()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Array<Byte> =>
                let val = v
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: DateTime =>
                match (oid) {
                    case 1082 =>
                        // date
                        let ymd = DateTime.of(year: v.year, month: v.month, dayOfMonth: v.dayOfMonth, hour: 0,
                            minute: 0, second: 0, nanosecond: 0, timeZone: TimeZone.UTC)
                        let ymdUnix = ymd.toUnixTimeStamp()
                        let dateEpoch =
                            DateTime.of(year: 2000, month: 1, dayOfMonth: 1, hour: 0, minute: 0, second: 0,
                            nanosecond: 0, timeZone: TimeZone.UTC).toUnixTimeStamp()
                        let secSinceDateEpoch = (ymdUnix - dateEpoch).toSeconds()
                        let daysSinceDateEpoch = secSinceDateEpoch / 86400
                        return BindParameter(4, Int32(daysSinceDateEpoch).toBeBytes())
                    case 1083 | 1183 => // time 
                        throw SqlException("current not support convert to time[${oid}]")
                    case 1266 | 1270 => // timetz 
                        throw SqlException("current not support convert to timetz[${oid}]")
                    case 1114 | 1184 =>
                        // timestamp
                        let msecSinceUnixEpoch: Int64 = v.toUnixTimeStamp().toSeconds() * 1000000 + v.nanosecond / 1000
                        let msecSinceY2K: Int64 = msecSinceUnixEpoch - microsecFromUnixEpochToY2K
                        return BindParameter(8, msecSinceY2K.toBeBytes())
                    case _ => throw SqlException("DateTime[${v}] can't convert to ${oid}")
                }

            case _ => throw SqlException("not supported type")
        }
    }
}
