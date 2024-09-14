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

internal import std.convert.*
internal import opengauss.utils.formatTS
public import opengauss.pgconn.{SqlArray}

public class Rows <: QueryResult {
    let rr: ResultReader
    let closed = AtomicBool(false)

    public init(rr: ResultReader) {
        this.rr = rr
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
        rr.close()
    }

    /*
     * 返回 SELECT 结果列个数
     */
    public prop columnInfos: Array<ColumnInfo> {
        get() {
            let cis = ArrayList<ColumnInfo>(rr.columns.size)
            for (fd in rr.columns) {
                cis.append(fd2column(fd))
            }
            return cis.toArray()
        }
    }

    /*
     * 向后移动一行，必须先调用一次 next 才能移动到第一行，第二次调用移动到第二行，依此类推。
     * 当返回 false 时结束。当是 false 时调用其它 get 函数会抛异常。
     * 返回值 Bool - 存在下一行则返回true，否则返回false
     */
    public func next(values: Array<SqlDbType>): Bool {
        match (rr.nextRow()) {
            case Ok(m) => if (m == false) {
                this.close()
                return false
            }
            case Err(e) => throw e
        }
        for (i in 0..values.size) {
            fillData(values[i], rr.values[i], rr.columns[i])
        }

        return true
    }

    func fillData(outer: SqlDbType, df: DataField, fd: FieldDescription): Unit {
        if (df.valLen == -1) {
            match (outer) {
                case v: SqlNullableBool => v.value = None
                case v: SqlNullableChar => v.value = None
                case v: SqlNullableVarchar => v.value = None
                case v: SqlNullableBinary => v.value = None
                case v: SqlNullableVarBinary => v.value = None
                case v: SqlNullableBlob => v.value = None
                case v: SqlNullableClob => v.value = None
                case v: SqlNullableByte => v.value = None
                case v: SqlNullableSmallInt => v.value = None
                case v: SqlNullableInteger => v.value = None
                case v: SqlNullableBigInt => v.value = None
                case v: SqlNullableReal => v.value = None
                case v: SqlNullableDouble => v.value = None
                case v: SqlNullableDate => v.value = None
                case v: SqlNullableTime => v.value = None
                case v: SqlNullableTimeTz => v.value = None
                case v: SqlNullableTimestamp => v.value = None
                case v: SqlNullableInterval => v.value = None
                case _ => throw SqlException("not supported type ${outer.name}")
            }
            return
        }
        match (fd.datatypeOid) {
            case 1000 | 1001 | 1002 | 1005 | 1007 | 1016 | 1009 | 199 | 143 | 1021 | 1022 | 1015 | 1182 | 1183 | 1115 | 1185 | 1270 =>
                match (outer) {
                    case v: SqlArray<?Bool> => v.value = getSqlArrayValue<Bool>(df.val, fd.fmtCode)
                    case v: SqlArray<?Float32> => v.value = getSqlArrayValue<Float32>(df.val, fd.fmtCode)
                    case v: SqlArray<?Float64> => v.value = getSqlArrayValue<Float64>(df.val, fd.fmtCode)
                    case v: SqlArray<?Int8> => v.value = getSqlArrayValue<Int8>(df.val, fd.fmtCode)
                    case v: SqlArray<?Int16> => v.value = getSqlArrayValue<Int16>(df.val, fd.fmtCode)
                    case v: SqlArray<?Int32> => v.value = getSqlArrayValue<Int32>(df.val, fd.fmtCode)
                    case v: SqlArray<?Int64> => v.value = getSqlArrayValue<Int64>(df.val, fd.fmtCode)
                    case v: SqlArray<?String> => v.value = getSqlArrayValue<String>(df.val, fd.fmtCode)
                    case v: SqlArray<?Array<UInt8>> => v.value = getSqlArrayValue<Array<UInt8>>(df.val, fd.fmtCode)
                    case v: SqlArray<?DateTime> => v.value = getSqlArrayValue<DateTime>(df.val, fd.fmtCode)
                    case _ => throw SqlException("not supported type ${outer.name}")
                }
                return
            case _ => ()
        }
        match (PGTypeMap.get(fd.datatypeOid)) {
            case Some(fromFunc) =>
                let v = fromFunc(df.val, fd.fmtCode)
                match (v) {
                    case value: Bool =>
                        match (outer) {
                            case v: SqlBool => v.value = value
                            case v: SqlNullableBool => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: String =>
                        match (outer) {
                            case v: SqlChar => v.value = value
                            case v: SqlVarchar => v.value = value
                            case v: SqlNullableChar => v.value = value
                            case v: SqlNullableVarchar => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: Array<Byte> =>
                        match (outer) {
                            case v: SqlBinary => v.value = value
                            case v: SqlVarBinary => v.value = value
                            case v: SqlNullableBinary => v.value = value
                            case v: SqlNullableVarBinary => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: InputStream =>
                        match (outer) {
                            case v: SqlBlob => v.value = value
                            case v: SqlClob => v.value = value
                            case v: SqlNullableBlob => v.value = value
                            case v: SqlNullableClob => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: Int8 =>
                        match (outer) {
                            case v: SqlByte => v.value = value
                            case v: SqlNullableByte => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: Int16 =>
                        match (outer) {
                            case v: SqlSmallInt => v.value = value
                            case v: SqlNullableSmallInt => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: Int32 =>
                        match (outer) {
                            case v: SqlInteger => v.value = value
                            case v: SqlNullableInteger => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: Int64 =>
                        match (outer) {
                            case v: SqlBigInt => v.value = value
                            case v: SqlNullableBigInt => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: Float32 =>
                        match (outer) {
                            case v: SqlReal => v.value = value
                            case v: SqlNullableReal => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: Float64 =>
                        match (outer) {
                            case v: SqlDouble => v.value = value
                            case v: SqlNullableDouble => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: DateTime =>
                        match (outer) {
                            case v: SqlDate => v.value = value
                            case v: SqlTime => v.value = value
                            case v: SqlTimeTz => v.value = value
                            case v: SqlTimestamp => v.value = value
                            case v: SqlNullableDate => v.value = value
                            case v: SqlNullableTime => v.value = value
                            case v: SqlNullableTimeTz => v.value = value
                            case v: SqlNullableTimestamp => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case value: Duration =>
                        match (outer) {
                            case v: SqlInterval => v.value = value
                            case v: SqlNullableInterval => v.value = value
                            case _ => throw SqlException("not supported type ${outer.name}")
                        }
                    case _ => throw SqlException("not supported type ${outer.name}")
                }
            case _ => throw SqlException("not supported type ${oid2typename(fd.datatypeOid)}")
        }
    }
}
