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
package driver

from std import io.*
from std import time.*
from std import format.*
import utils.{BytesExtension, inputStreamToBytes, getCurrentThreadId}

let stmtIdSeed = AtomicInt64(1)

public class Stmt <: Statement {
    let stDesc: StmtDescription
    let cn: PgConn
    let name: String
    let stmtId: Int64

    let closed = AtomicBool(false)

    public init(stDesc: StmtDescription, cn: PgConn) {
        this.stDesc = stDesc
        this.cn = cn
        this.stmtId = stmtIdSeed.fetchAdd(1)
        this.name = "${DateTime.now()} ${stmtId}"
        stDesc.localname = name
    }

    public func getStmtId(): Int64 {
        return stmtId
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
        try {
            closed.store(true)
            cn.closeStmt(stDesc.name)
        } finally {
            cn.unlock(name)
        }
    }

    public func setOption(key: String, value: String): Unit {
        // 目前没有针对statement的option
    }

    /*
     * 预执行 sql 语句中，占位的参数个数
     */
    public prop parameterColumnInfos: Array<ColumnInfo> {
        get() {
            // 这个目前不支持，因为看起来不支持也能满足通信需要
            let cis = ArrayList<ColumnInfo>(stDesc.fields.size)
            for (fd in stDesc.fields) {
                cis.append(fd2column(fd))
            }
            return cis.toArray()
        }
    }

    public func update(params: Array<SqlDbType>): UpdateResult {
        if (isClosed()) {
            throw SqlException("the statement is closed")
        }
        while (true) {
            // 锁连接，这个可以选择往外抛异常，和一直等待，目前暂时做一直等待处理，后续增加配置处理
            match (cn.lock(name)) {
                case Some(v) =>
                    logger.info("${v.message}. sleep 1 second and try again")
                    sleep(Duration.second)
                case _ => break
            }
        }

        var threadid = getCurrentThreadId()
        var pgConnContext = PgConnInterceptorContext(cn.getConnId(), threadid, cn.getHost(), cn.getPort())
        var context = StmtInterceptorContext(pgConnContext, stmtId, stDesc.sql)
        try {
            StmtInterceptorManager.instance().updateStart(context)
            let values = ArrayList<BindParameter>()
            for (i in 0..params.size) {
                let p = params[i]
                let oid = 0i32 //stDesc.paramOIDs[i]
                try {
                    values.append(bindParams(p, oid))
                } catch (ex: Exception) {
                    var err = "bind the ${i} param error: ${ex.toString()}"
                    logger.error(err)
                    throw SqlException(err)
                }
            }
            match (stDesc.parse) {
                case Some(v) => cn.send(v)
                case _ => ()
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
                                Int64(Int32.from_be(df.val))
                        case _ => 0
                    }
                }
            }
            var ra = RowsAffected(rr.rows(), lastInsertId)
            StmtInterceptorManager.instance().updateSuccess(context)
            return ra
        } catch (ex: Exception) {
            StmtInterceptorManager.instance().updateException(context, ex)
            throw ex
        }
    }

    public func query(params: Array<SqlDbType>): QueryResult {
        if (isClosed()) {
            throw SqlException("the statement is closed")
        }
        while (true) {
            // 锁连接，这个可以选择往外抛异常，和一直等待，目前暂时做一直等待处理，后续增加配置处理
            match (cn.lock(name)) {
                case Some(v) =>
                    logger.info("${v.message}. sleep 1 second and try again")
                    sleep(Duration.second)
                case _ => break
            }
        }
        var threadid = getCurrentThreadId()
        var pgConnContext = PgConnInterceptorContext(cn.getConnId(), threadid, cn.getHost(), cn.getPort())
        var context = StmtInterceptorContext(pgConnContext, stmtId, stDesc.sql)
        try {
            StmtInterceptorManager.instance().queryStart(context)
            let values = ArrayList<BindParameter>()
            for (i in 0..params.size) {
                let p = params[i]
                let oid = 0i32 //stDesc.paramOIDs.size>i?stDesc.paramOIDs[i]:0i32
                values.append(bindParams(p, oid))
            }
            match (stDesc.parse) {
                case Some(v) => cn.send(v)
                case _ => ()
            }
            let rr = cn.execPrepared(stDesc, values.toArray())
            var qa = Rows(rr)
            StmtInterceptorManager.instance().querySuccess(context)
            return qa
        } catch (ex: Exception) {
            StmtInterceptorManager.instance().queryException(context, ex)
            throw ex
        }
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
            case p: SqlNullableChar => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableVarchar => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableBinary => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableVarBinary => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableBlob => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableClob => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableBool => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableByte => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableSmallInt => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableInteger => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableBigInt => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableReal => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableDouble => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableDate => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableTime => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableTimeTz => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableTimestamp => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case p: SqlNullableInterval => match (p.value) {
                case Some(v) => return bindValue(v, oid)
                case None => ()
            }
            case _ => throw SqlException("not supported type ${param.name}")
        }

        return BindParameter(-1, [])
    }

    func bindValue(value: Any, oid: Int32): BindParameter {
        // bindValue目前都使用String的方式
        match (value) {
            case v: Bool =>
                let val: UInt8
                if (v) {
                    val = 1
                } else {
                    val = 0
                }
                let valstr = val.toString().toArray()
                let len: Int32 = Int32(valstr.size)
                return BindParameter(len, valstr)
            case v: Int8 =>
                let valstr = v.toString().toArray()
                let len: Int32 = Int32(valstr.size)
                return BindParameter(len, valstr)
            case v: Int16 =>
                let valstr = v.toString().toArray()
                let len: Int32 = Int32(valstr.size)
                return BindParameter(len, valstr)
            case v: Int32 =>
                let valstr = v.toString().toArray()
                let len: Int32 = Int32(valstr.size)
                return BindParameter(len, valstr)
            case v: Int64 =>
                let valstr = v.toString().toArray()
                let len: Int32 = Int32(valstr.size)
                return BindParameter(len, valstr)
            case v: Float32 =>
                let valstr = v.toString().toArray()
                let len: Int32 = Int32(valstr.size)
                return BindParameter(len, valstr)
            case v: Float64 =>
                let valstr = v.toString().toArray()
                let len: Int32 = Int32(valstr.size)
                return BindParameter(len, valstr)
            case v: String =>
                let val = v.toArray()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Array<Byte> =>
                let val = v
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val, true)
            case v: InputStream =>
                let val = inputStreamToBytes(v)
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val, true)
            case v: DateTime =>
                let valstr = v.toString("yyyy-MM-dd HH:mm:ss.SSSO")
                let val = valstr.toArray()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case v: Duration =>
                let valstr = toDurationStr(v)
                let val = valstr.toArray()
                let len: Int32 = Int32(val.size)
                return BindParameter(len, val)
            case _ => throw SqlException("not supported type")
        }
    }

    func toDurationStr(duration: Duration): String {
        var seconds = duration.toSeconds()
        let days = seconds / Duration.day.toSeconds()
        seconds -= days * Duration.day.toSeconds()
        let hours = seconds / Duration.hour.toSeconds()
        seconds -= hours * Duration.hour.toSeconds()
        let minutes = seconds / Duration.minute.toSeconds()
        seconds -= minutes * Duration.minute.toSeconds()
        return "P0-0-${days}T${hours}:${minutes}:${seconds}"
    }
}
