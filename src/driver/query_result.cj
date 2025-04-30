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

import std.collection.*
internal import std.convert.*
import std.database.sql.*
import std.io.*
import std.sync.*
import std.time.*
import opengauss.pgconn.*
import opengauss.proto3.*
import opengauss.slog
internal import opengauss.utils.formatTS
import opengauss.utils.bytesToString
public import opengauss.pgconn.{SqlArray, bytesToDateTime, stringToDateTime}

public class Rows <: QueryResult {
    let rr: ResultReader
    let closed = AtomicBool(false)

    let logger = slog.Default()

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
                cis.add(fd2column(fd))
            }
            return cis.toArray()
        }
    }

    public func get<T>(index: Int): T {
        getOrNull<T>(index).getOrThrow() {
            NoneValueException("value index(${index}) of row is None")
        }
    }

    public func getOrNull<T>(index: Int): ?T {
        if (index > rr.values.size) {
            throw SqlException("the value index(${index}) is more than the column count(${rr.values.size})")
        }
        let df = rr.values[index]
        if (df.valLen == -1) {
            return None
        }
        let fd = rr.columns[index]

        var dfval = df.val
        match (fd.datatypeOid) {
            case 0x58 =>
                // blob，因为返回是字符串，因此需要把两个字节合并为一个字节
                dfval = convertBlob(df.val)
            case 0x56 =>
                // raw，因为返回是字符串，因此需要把两个字节合并为一个字节
                dfval = convertBlob(df.val)
            case 0x11 =>
                // bytea，因为返回是字符串，因此需要把两个字节合并为一个字节
                dfval = convertBytea(df.val)
            case _ => ()
        }

        let outer: ?T = None
        match (outer) {
            case v: ?String => return bytesToString(dfval) as T
            case _ => ()
        }
        match (fd.datatypeOid) {
            case 1000 | 1001 | 1002 | 1005 | 1007 | 1016 | 1009 | 199 | 143 | 1021 | 1022 | 1015 | 1182 | 1183 | 1115
                | 1185 | 1270 => match (outer) {
                case v: ?Array<Bool> => return getSqlArrayValue<Bool>(dfval, fd.fmtCode) as T
                case v: ?Array<Float32> => return getSqlArrayValue<Float32>(dfval, fd.fmtCode) as T
                case v: ?Array<Float64> => return getSqlArrayValue<Float64>(dfval, fd.fmtCode) as T
                case v: ?Array<Int8> => return getSqlArrayValue<Int8>(dfval, fd.fmtCode) as T
                case v: ?Array<Int16> => return getSqlArrayValue<Int16>(dfval, fd.fmtCode) as T
                case v: ?Array<Int32> => return getSqlArrayValue<Int32>(dfval, fd.fmtCode) as T
                case v: ?Array<Int64> => return getSqlArrayValue<Int64>(dfval, fd.fmtCode) as T
                case v: ?Array<String> => return getSqlArrayValue<String>(dfval, fd.fmtCode) as T
                case v: ?Array<Array<UInt8>> => return getSqlArrayValue<Array<UInt8>>(dfval, fd.fmtCode) as T
                case v: ?Array<DateTime> => return getSqlArrayValue<DateTime>(dfval, fd.fmtCode) as T
                case _ => throw SqlException("not supported type of param ${index} and the column is ${fd.name}")
            }
            case _ => ()
        }
        match (PGTypeMap.get(fd.datatypeOid)) {
            case Some(fromFunc) =>
                let v = fromFunc(dfval, fd.fmtCode)
                match (v) {
                    case value: Bool => match (outer) {
                        case v: ?Bool => return value as T
                        case v: ?String => return value.toString() as T
                        case v: ?Array<Byte> => return value.toString().toArray() as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Int8 => return if (value) {
                            1
                        } else {
                            0
                        } as T
                        case v: ?Int16 => return if (value) {
                            1
                        } else {
                            0
                        } as T
                        case v: ?Int32 => return if (value) {
                            1
                        } else {
                            0
                        } as T
                        case v: ?Int64 => return if (value) {
                            1
                        } else {
                            0
                        } as T
                        case v: ?Float16 => return if (value) {
                            1.0f16
                        } else {
                            0.0f16
                        } as T
                        case v: ?Float32 => return if (value) {
                            1.0f32
                        } else {
                            0.0f32
                        } as T
                        case v: ?Float64 => return if (value) {
                            1.0f64
                        } else {
                            0.0f64
                        } as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: String => match (outer) {
                        case v: ?Rune => return value.toRuneArray()[0] as T
                        case v: ?String => return value as T
                        case v: ?Array<Byte> => return value.toArray() as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Bool => return parseBool(bytesToString(dfval).trimAscii()) as T
                        case v: ?Int8 => return Int8.parse(bytesToString(dfval).trimAscii()) as T
                        case v: ?Int16 => return Int16.parse(bytesToString(dfval).trimAscii()) as T
                        case v: ?Int32 => return Int32.parse(bytesToString(dfval).trimAscii()) as T
                        case v: ?Int64 => return Int64.parse(bytesToString(dfval).trimAscii()) as T
                        case v: ?Float16 => return Float16.parse(bytesToString(dfval).trimAscii()) as T
                        case v: ?Float32 => return Float32.parse(bytesToString(dfval).trimAscii()) as T
                        case v: ?Float64 => return Float64.parse(bytesToString(dfval).trimAscii()) as T
                        case v: ?DateTime => return bytesToDateTime(dfval) as T
                        case v: ?Duration => return parseDurationStr(bytesToString(dfval)) as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: Array<Byte> => match (outer) {
                        case v: ?Array<Byte> => return value as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: InputStream => match (outer) {
                        case v: ?InputStream => return value as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: Int8 => match (outer) {
                        case v: ?Int8 => return Int8(value) as T
                        case v: ?Int16 => return Int16(value) as T
                        case v: ?Int32 => return Int32(value) as T
                        case v: ?Int64 => return Int64(value) as T
                        case v: ?String => return value.toString() as T
                        case v: ?Rune => return value.toString().toRuneArray()[0] as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Array<Byte> => return value.toString().toArray() as T
                        case v: ?Bool => return if (value == 0) {
                            false
                        } else {
                            true
                        } as T
                        case v: ?Float16 => return Float16(value) as T
                        case v: ?Float32 => return Float32(value) as T
                        case v: ?Float64 => return Float64(value) as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: Int16 => match (outer) {
                        case v: ?Int8 => return Int8(value) as T
                        case v: ?Int16 => return Int16(value) as T
                        case v: ?Int32 => return Int32(value) as T
                        case v: ?Int64 => return Int64(value) as T
                        case v: ?String => return value.toString() as T
                        case v: ?Rune => return value.toString().toRuneArray()[0] as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Array<Byte> => return value.toString().toArray() as T
                        case v: ?Bool => return if (value == 0) {
                            false
                        } else {
                            true
                        } as T
                        case v: ?Float16 => return Float16(value) as T
                        case v: ?Float32 => return Float32(value) as T
                        case v: ?Float64 => return Float64(value) as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: Int32 => match (outer) {
                        case v: ?Int8 => return Int8(value) as T
                        case v: ?Int16 => return Int16(value) as T
                        case v: ?Int32 => return Int32(value) as T
                        case v: ?Int64 => return Int64(value) as T
                        case v: ?String => return value.toString() as T
                        case v: ?Rune => return value.toString().toRuneArray()[0] as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Array<Byte> => return value.toString().toArray() as T
                        case v: ?Bool => return if (value == 0) {
                            false
                        } else {
                            true
                        } as T
                        case v: ?Float16 => return Float16(value) as T
                        case v: ?Float32 => return Float32(value) as T
                        case v: ?Float64 => return Float64(value) as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: Int64 => match (outer) {
                        case v: ?Int8 => return Int8(value) as T
                        case v: ?Int16 => return Int16(value) as T
                        case v: ?Int32 => return Int32(value) as T
                        case v: ?Int64 => return Int64(value) as T
                        case v: ?String => return value.toString() as T
                        case v: ?Rune => return value.toString().toRuneArray()[0] as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Array<Byte> => return value.toString().toArray() as T
                        case v: ?Bool => return if (value == 0) {
                            false
                        } else {
                            true
                        } as T
                        case v: ?Float16 => return Float16(value) as T
                        case v: ?Float32 => return Float32(value) as T
                        case v: ?Float64 => return Float64(value) as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: Float32 => match (outer) {
                        case v: ?Int8 => return Int8(value) as T
                        case v: ?Int16 => return Int16(value) as T
                        case v: ?Int32 => return Int32(value) as T
                        case v: ?Int64 => return Int64(value) as T
                        case v: ?String => return value.toString() as T
                        case v: ?Rune => return value.toString().toRuneArray()[0] as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Array<Byte> => return value.toString().toArray() as T
                        case v: ?Bool => return if (value == 0.0) {
                            false
                        } else {
                            true
                        } as T
                        case v: ?Float16 => return Float16(value) as T
                        case v: ?Float32 => return Float32(value) as T
                        case v: ?Float64 => return Float64(value) as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: Float64 => match (outer) {
                        case v: ?Int8 => return Int8(value) as T
                        case v: ?Int16 => return Int16(value) as T
                        case v: ?Int32 => return Int32(value) as T
                        case v: ?Int64 => return Int64(value) as T
                        case v: ?String => return value.toString() as T
                        case v: ?Rune => return value.toString().toRuneArray()[0] as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Array<Byte> => return value.toString().toArray() as T
                        case v: ?Bool => return if (value == 0.0) {
                            false
                        } else {
                            true
                        } as T
                        case v: ?Float16 => return Float16(value) as T
                        case v: ?Float32 => return Float32(value) as T
                        case v: ?Float64 => return Float64(value) as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: DateTime => match (outer) {
                        case v: ?DateTime => return value as T
                        case v: ?String => return value.format("yyyy-MM-dd HH:mm:ss.SSO") as T
                        case v: ?Rune => return value.format("yyyy-MM-dd HH:mm:ss.SSO").toRuneArray()[0] as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray())
                            return bas as T
                        case v: ?Array<Byte> => return value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray() as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case value: Duration => match (outer) {
                        case v: ?Duration => return value as T
                        case v: ?String => return value.toString() as T
                        case v: ?Rune => return value.toString().toRuneArray()[0] as T
                        case v: ?InputStream =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            return bas as T
                        case v: ?Array<Byte> => return value.toString().toArray() as T
                        case _ => throw SqlException(
                            "not supported type of param ${index} and the column is ${fd.name}")
                    }
                    case _ => throw SqlException("not supported type of param ${index} and the column is ${fd.name}")
                }
            // 不知道的类型直接通过string来解析
            case _ => match (outer) {
                case v: ?Array<Bool> => return getSqlArrayValue<Bool>(dfval, fd.fmtCode) as T
                case v: ?Array<Float32> => return getSqlArrayValue<Float32>(dfval, fd.fmtCode) as T
                case v: ?Array<Float64> => return getSqlArrayValue<Float64>(dfval, fd.fmtCode) as T
                case v: ?Array<Int8> => return getSqlArrayValue<Int8>(dfval, fd.fmtCode) as T
                case v: ?Array<Int16> => return getSqlArrayValue<Int16>(dfval, fd.fmtCode) as T
                case v: ?Array<Int32> => return getSqlArrayValue<Int32>(dfval, fd.fmtCode) as T
                case v: ?Array<Int64> => return getSqlArrayValue<Int64>(dfval, fd.fmtCode) as T
                case v: ?Array<String> => return getSqlArrayValue<String>(dfval, fd.fmtCode) as T
                case v: ?Array<Array<UInt8>> => return getSqlArrayValue<Array<UInt8>>(dfval, fd.fmtCode) as T
                case v: ?Array<DateTime> => return getSqlArrayValue<DateTime>(dfval, fd.fmtCode) as T
                case v: ?Rune => return bytesToString(dfval).toRuneArray()[0] as T
                case v: ?String => return bytesToString(dfval) as T
                case v: ?InputStream =>
                    var bas = ByteBuffer()
                    bas.write(dfval.toArray())
                    return bas as T
                case v: ?Array<Byte> => return dfval as T
                case v: ?Bool => return parseBool(bytesToString(dfval).trimAscii()) as T
                case v: ?Int8 => return Int8.parse(bytesToString(dfval).trimAscii()) as T
                case v: ?Int16 => return Int16.parse(bytesToString(dfval).trimAscii()) as T
                case v: ?Int32 => return Int32.parse(bytesToString(dfval).trimAscii()) as T
                case v: ?Int64 => return Int64.parse(bytesToString(dfval).trimAscii()) as T
                case v: ?Float16 => return Float16.parse(bytesToString(dfval).trimAscii()) as T
                case v: ?Float32 => return Float32.parse(bytesToString(dfval).trimAscii()) as T
                case v: ?Float64 => return Float64.parse(bytesToString(dfval).trimAscii()) as T
                case v: ?DateTime => return bytesToDateTime(dfval) as T
                case v: ?Duration => return parseDurationStr(bytesToString(dfval)) as T
                case _ => throw SqlException("not supported type of param ${index} and the column is ${fd.name}")
            }
        }
        None
    }

    public func next(): Bool {
        if (rr.nextRow() == false) {
            this.close()
            return false
        }
        return true
    }

    /*
     * 向后移动一行，必须先调用一次 next 才能移动到第一行，第二次调用移动到第二行，依此类推。
     * 当返回 false 时结束。当是 false 时调用其它 get 函数会抛异常。
     * 返回值 Bool - 存在下一行则返回true，否则返回false
     */
    public func next(values: Array<SqlDbType>): Bool {
        if (isClosed()) {
            return false
        }
        if (rr.nextRow() == false) {
            this.close()
            return false
        }
        if (values.size > rr.values.size) {
            throw SqlException("the value count(${values.size}) is more than the column count(${rr.values.size})")
        } else if (values.size < rr.values.size) {
            let sb = StringBuilder();
            sb.append("(")
            for (index in values.size..rr.values.size) {
                if (index > values.size) {
                    sb.append(", ")
                }
                sb.append(rr.columns[index].name)
            }
            sb.append(")")
            logger.warn(
                "the value count(${values.size}) is less than the column count(${rr.values.size}). the values of column ${sb.toString()} will be ignored."
            )
        }
        for (i in 0..values.size) {
            try {
                fillData(values[i], rr.values[i], rr.columns[i], i)
            } catch (e: SqlException) {
                // sql异常直接抛出
                throw e
            } catch (e: Exception) {
                // 普通异常转换为sql异常抛出
                var err = ""
                if (rr.columns.size > i) {
                    err = "cannot get the value of the param ${i + 1} and the column is ${rr.columns[i].name}. the value is ${bytesToString(rr.values[i].val, true)}. fillData error: ${e.toString()}"
                } else {
                    err = "cannot get the value of the param ${i + 1}. the value is ${bytesToString(rr.values[i].val, true)}. fillData error: ${e.toString()}"
                }
                logger.error("${err}")
                throw SqlException(err)
            }
        }

        return true
    }

    func fillData(outer: SqlDbType, df: DataField, fd: FieldDescription, paramindex: Int64): Unit {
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
                case v: SqlVarchar => v.value = bytesToString(df.val)
                case _ => throw SqlException(
                    "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
            }
            return
        }
        var dfval = df.val
        match (fd.datatypeOid) {
            case 0x58 =>
                // blob，因为返回是字符串，因此需要把两个字节合并为一个字节
                dfval = convertBlob(df.val)
            case 0x56 =>
                // raw，因为返回是字符串，因此需要把两个字节合并为一个字节
                dfval = convertBlob(df.val)
            case 0x11 =>
                // bytea，因为返回是字符串，因此需要把两个字节合并为一个字节
                dfval = convertBytea(df.val)
            case _ => ()
        }
        match (outer) {
            case v: SqlVarchar =>
                v.value = bytesToString(dfval)
                return
            case v: SqlNullableVarchar =>
                v.value = bytesToString(dfval)
                return
            case v: SqlChar =>
                v.value = bytesToString(dfval)
                return
            case v: SqlNullableChar =>
                v.value = bytesToString(dfval)
                return
            case _ => ()
        }
        match (fd.datatypeOid) {
            case 1000 | 1001 | 1002 | 1005 | 1007 | 1016 | 1009 | 199 | 143 | 1021 | 1022 | 1015 | 1182 | 1183 | 1115
                | 1185 | 1270 =>
                match (outer) {
                    case v: SqlArray<?Bool> => v.value = getSqlArrayValue<Bool>(dfval, fd.fmtCode)
                    case v: SqlArray<?Float32> => v.value = getSqlArrayValue<Float32>(dfval, fd.fmtCode)
                    case v: SqlArray<?Float64> => v.value = getSqlArrayValue<Float64>(dfval, fd.fmtCode)
                    case v: SqlArray<?Int8> => v.value = getSqlArrayValue<Int8>(dfval, fd.fmtCode)
                    case v: SqlArray<?Int16> => v.value = getSqlArrayValue<Int16>(dfval, fd.fmtCode)
                    case v: SqlArray<?Int32> => v.value = getSqlArrayValue<Int32>(dfval, fd.fmtCode)
                    case v: SqlArray<?Int64> => v.value = getSqlArrayValue<Int64>(dfval, fd.fmtCode)
                    case v: SqlArray<?String> => v.value = getSqlArrayValue<String>(dfval, fd.fmtCode)
                    case v: SqlArray<?Array<UInt8>> => v.value = getSqlArrayValue<Array<UInt8>>(dfval, fd.fmtCode)
                    case v: SqlArray<?DateTime> => v.value = getSqlArrayValue<DateTime>(dfval, fd.fmtCode)
                    case _ => throw SqlException(
                        "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                }
                return
            case _ => ()
        }
        match (PGTypeMap.get(fd.datatypeOid)) {
            case Some(fromFunc) =>
                let v = fromFunc(dfval, fd.fmtCode)
                match (v) {
                    case value: Bool => match (outer) {
                        case v: SqlBool => v.value = value
                        case v: SqlNullableBool => v.value = value
                        case v: SqlVarchar => v.value = value.toString()
                        case v: SqlNullableVarchar => v.value = value.toString()
                        case v: SqlChar => v.value = value.toString()
                        case v: SqlNullableChar => v.value = value.toString()
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.toString().toArray()
                        case v: SqlNullableBinary => v.value = value.toString().toArray()
                        case v: SqlVarBinary => v.value = value.toString().toArray()
                        case v: SqlNullableVarBinary => v.value = value.toString().toArray()
                        case v: SqlByte =>
                            if (value) {
                                v.value = 1
                            } else {
                                v.value = 0
                            }
                        case v: SqlNullableByte =>
                            if (value) {
                                v.value = 1
                            } else {
                                v.value = 0
                            }
                        case v: SqlSmallInt =>
                            if (value) {
                                v.value = 1
                            } else {
                                v.value = 0
                            }
                        case v: SqlNullableSmallInt =>
                            if (value) {
                                v.value = 1
                            } else {
                                v.value = 0
                            }
                        case v: SqlInteger =>
                            if (value) {
                                v.value = 1
                            } else {
                                v.value = 0
                            }
                        case v: SqlNullableInteger =>
                            if (value) {
                                v.value = 1
                            } else {
                                v.value = 0
                            }
                        case v: SqlBigInt =>
                            if (value) {
                                v.value = 1
                            } else {
                                v.value = 0
                            }
                        case v: SqlNullableBigInt =>
                            if (value) {
                                v.value = 1
                            } else {
                                v.value = 0
                            }
                        case v: SqlReal =>
                            if (value) {
                                v.value = 1.0f32
                            } else {
                                v.value = 0.0f32
                            }
                        case v: SqlNullableReal =>
                            if (value) {
                                v.value = 1.0f32
                            } else {
                                v.value = 0.0f32
                            }
                        case v: SqlDouble =>
                            if (value) {
                                v.value = 1.0f64
                            } else {
                                v.value = 0.0f64
                            }
                        case v: SqlNullableDouble =>
                            if (value) {
                                v.value = 1.0f64
                            } else {
                                v.value = 0.0f64
                            }
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: String => match (outer) {
                        case v: SqlChar => v.value = value
                        case v: SqlNullableChar => v.value = value
                        case v: SqlVarchar => v.value = value
                        case v: SqlNullableVarchar => v.value = value
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(dfval.toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(dfval.toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = dfval
                        case v: SqlNullableBinary => v.value = dfval
                        case v: SqlVarBinary => v.value = dfval
                        case v: SqlNullableVarBinary => v.value = dfval
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(dfval.toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(dfval.toArray())
                            v.value = bas
                        case v: SqlBool => v.value = parseBool(bytesToString(dfval).trimAscii())
                        case v: SqlNullableBool => v.value = parseBool(bytesToString(dfval).trimAscii())
                        case v: SqlByte => v.value = Int8.parse(bytesToString(dfval).trimAscii())
                        case v: SqlNullableByte => v.value = Int8.parse(bytesToString(dfval).trimAscii())
                        case v: SqlSmallInt => v.value = Int16.parse(bytesToString(dfval).trimAscii())
                        case v: SqlNullableSmallInt => v.value = Int16.parse(bytesToString(dfval).trimAscii())
                        case v: SqlInteger => v.value = Int32.parse(bytesToString(dfval).trimAscii())
                        case v: SqlNullableInteger => v.value = Int32.parse(bytesToString(dfval).trimAscii())
                        case v: SqlBigInt => v.value = Int64.parse(bytesToString(dfval).trimAscii())
                        case v: SqlNullableBigInt => v.value = Int64.parse(bytesToString(dfval).trimAscii())
                        case v: SqlReal => v.value = Float32.parse(bytesToString(dfval).trimAscii())
                        case v: SqlNullableReal => v.value = Float32.parse(bytesToString(dfval).trimAscii())
                        case v: SqlDouble => v.value = Float64.parse(bytesToString(dfval).trimAscii())
                        case v: SqlNullableDouble => v.value = Float64.parse(bytesToString(dfval).trimAscii())
                        case v: SqlDate => v.value = bytesToDateTime(dfval)
                        case v: SqlNullableDate => v.value = bytesToDateTime(dfval)
                        case v: SqlTime => v.value = bytesToDateTime(dfval)
                        case v: SqlNullableTime => v.value = bytesToDateTime(dfval)
                        case v: SqlTimeTz => v.value = bytesToDateTime(dfval)
                        case v: SqlNullableTimeTz => v.value = bytesToDateTime(dfval)
                        case v: SqlTimestamp => v.value = bytesToDateTime(dfval)
                        case v: SqlNullableTimestamp => v.value = bytesToDateTime(dfval)
                        case v: SqlInterval => v.value = parseDurationStr(bytesToString(dfval))
                        case v: SqlNullableInterval => v.value = parseDurationStr(bytesToString(dfval))
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: Array<Byte> => match (outer) {
                        case v: SqlBinary => v.value = value
                        case v: SqlNullableBinary => v.value = value
                        case v: SqlVarBinary => v.value = value
                        case v: SqlNullableVarBinary => v.value = value
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: InputStream => match (outer) {
                        case v: SqlBlob => v.value = value
                        case v: SqlNullableBlob => v.value = value
                        case v: SqlClob => v.value = value
                        case v: SqlNullableClob => v.value = value
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: Int8 => match (outer) {
                        case v: SqlByte => v.value = value
                        case v: SqlNullableByte => v.value = value
                        case v: SqlSmallInt => v.value = Int16(value)
                        case v: SqlNullableSmallInt => v.value = Int16(value)
                        case v: SqlInteger => v.value = Int32(value)
                        case v: SqlNullableInteger => v.value = Int32(value)
                        case v: SqlBigInt => v.value = Int64(value)
                        case v: SqlNullableBigInt => v.value = Int64(value)
                        case v: SqlVarchar => v.value = value.toString()
                        case v: SqlNullableVarchar => v.value = value.toString()
                        case v: SqlChar => v.value = value.toString()
                        case v: SqlNullableChar => v.value = value.toString()
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.toString().toArray()
                        case v: SqlNullableBinary => v.value = value.toString().toArray()
                        case v: SqlVarBinary => v.value = value.toString().toArray()
                        case v: SqlNullableVarBinary => v.value = value.toString().toArray()
                        case v: SqlBool =>
                            if (value == 0) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlNullableBool =>
                            if (value == 0) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlReal => v.value = Float32(value)
                        case v: SqlNullableReal => v.value = Float32(value)
                        case v: SqlDouble => v.value = Float64(value)
                        case v: SqlNullableDouble => v.value = Float64(value)
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: Int16 => match (outer) {
                        case v: SqlByte => v.value = Int8(value)
                        case v: SqlNullableByte => v.value = Int8(value)
                        case v: SqlSmallInt => v.value = value
                        case v: SqlNullableSmallInt => v.value = value
                        case v: SqlInteger => v.value = Int32(value)
                        case v: SqlNullableInteger => v.value = Int32(value)
                        case v: SqlBigInt => v.value = Int64(value)
                        case v: SqlNullableBigInt => v.value = Int64(value)
                        case v: SqlVarchar => v.value = value.toString()
                        case v: SqlNullableVarchar => v.value = value.toString()
                        case v: SqlChar => v.value = value.toString()
                        case v: SqlNullableChar => v.value = value.toString()
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.toString().toArray()
                        case v: SqlNullableBinary => v.value = value.toString().toArray()
                        case v: SqlVarBinary => v.value = value.toString().toArray()
                        case v: SqlNullableVarBinary => v.value = value.toString().toArray()
                        case v: SqlBool =>
                            if (value == 0) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlNullableBool =>
                            if (value == 0) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlReal => v.value = Float32(value)
                        case v: SqlNullableReal => v.value = Float32(value)
                        case v: SqlDouble => v.value = Float64(value)
                        case v: SqlNullableDouble => v.value = Float64(value)
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: Int32 => match (outer) {
                        case v: SqlByte => v.value = Int8(value)
                        case v: SqlNullableByte => v.value = Int8(value)
                        case v: SqlSmallInt => v.value = Int16(value)
                        case v: SqlNullableSmallInt => v.value = Int16(value)
                        case v: SqlInteger => v.value = value
                        case v: SqlNullableInteger => v.value = value
                        case v: SqlBigInt => v.value = Int64(value)
                        case v: SqlNullableBigInt => v.value = Int64(value)
                        case v: SqlVarchar => v.value = value.toString()
                        case v: SqlNullableVarchar => v.value = value.toString()
                        case v: SqlChar => v.value = value.toString()
                        case v: SqlNullableChar => v.value = value.toString()
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.toString().toArray()
                        case v: SqlNullableBinary => v.value = value.toString().toArray()
                        case v: SqlVarBinary => v.value = value.toString().toArray()
                        case v: SqlNullableVarBinary => v.value = value.toString().toArray()
                        case v: SqlBool =>
                            if (value == 0) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlNullableBool =>
                            if (value == 0) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlReal => v.value = Float32(value)
                        case v: SqlNullableReal => v.value = Float32(value)
                        case v: SqlDouble => v.value = Float64(value)
                        case v: SqlNullableDouble => v.value = Float64(value)
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: Int64 => match (outer) {
                        case v: SqlByte => v.value = Int8(value)
                        case v: SqlNullableByte => v.value = Int8(value)
                        case v: SqlSmallInt => v.value = Int16(value)
                        case v: SqlNullableSmallInt => v.value = Int16(value)
                        case v: SqlInteger => v.value = Int32(value)
                        case v: SqlNullableInteger => v.value = Int32(value)
                        case v: SqlBigInt => v.value = value
                        case v: SqlNullableBigInt => v.value = value
                        case v: SqlVarchar => v.value = value.toString()
                        case v: SqlNullableVarchar => v.value = value.toString()
                        case v: SqlChar => v.value = value.toString()
                        case v: SqlNullableChar => v.value = value.toString()
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.toString().toArray()
                        case v: SqlNullableBinary => v.value = value.toString().toArray()
                        case v: SqlVarBinary => v.value = value.toString().toArray()
                        case v: SqlNullableVarBinary => v.value = value.toString().toArray()
                        case v: SqlBool =>
                            if (value == 0) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlNullableBool =>
                            if (value == 0) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlReal => v.value = Float32(value)
                        case v: SqlNullableReal => v.value = Float32(value)
                        case v: SqlDouble => v.value = Float64(value)
                        case v: SqlNullableDouble => v.value = Float64(value)
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: Float32 => match (outer) {
                        case v: SqlByte => v.value = Int8(value)
                        case v: SqlNullableByte => v.value = Int8(value)
                        case v: SqlSmallInt => v.value = Int16(value)
                        case v: SqlNullableSmallInt => v.value = Int16(value)
                        case v: SqlInteger => v.value = Int32(value)
                        case v: SqlNullableInteger => v.value = Int32(value)
                        case v: SqlBigInt => v.value = Int64(value)
                        case v: SqlNullableBigInt => v.value = Int64(value)
                        case v: SqlReal => v.value = value
                        case v: SqlNullableReal => v.value = value
                        case v: SqlVarchar => v.value = value.toString()
                        case v: SqlNullableVarchar => v.value = value.toString()
                        case v: SqlChar => v.value = value.toString()
                        case v: SqlNullableChar => v.value = value.toString()
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.toString().toArray()
                        case v: SqlNullableBinary => v.value = value.toString().toArray()
                        case v: SqlVarBinary => v.value = value.toString().toArray()
                        case v: SqlNullableVarBinary => v.value = value.toString().toArray()
                        case v: SqlBool =>
                            if (value == 0.0f32) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlNullableBool =>
                            if (value == 0.0f32) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlDouble => v.value = Float64(value)
                        case v: SqlNullableDouble => v.value = Float64(value)
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: Float64 => match (outer) {
                        case v: SqlByte => v.value = Int8(value)
                        case v: SqlNullableByte => v.value = Int8(value)
                        case v: SqlSmallInt => v.value = Int16(value)
                        case v: SqlNullableSmallInt => v.value = Int16(value)
                        case v: SqlInteger => v.value = Int32(value)
                        case v: SqlNullableInteger => v.value = Int32(value)
                        case v: SqlBigInt => v.value = Int64(value)
                        case v: SqlNullableBigInt => v.value = Int64(value)
                        case v: SqlReal => v.value = Float32(value)
                        case v: SqlNullableReal => v.value = Float32(value)
                        case v: SqlDouble => v.value = value
                        case v: SqlNullableDouble => v.value = value
                        case v: SqlVarchar => v.value = value.toString()
                        case v: SqlNullableVarchar => v.value = value.toString()
                        case v: SqlChar => v.value = value.toString()
                        case v: SqlNullableChar => v.value = value.toString()
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.toString().toArray()
                        case v: SqlNullableBinary => v.value = value.toString().toArray()
                        case v: SqlVarBinary => v.value = value.toString().toArray()
                        case v: SqlNullableVarBinary => v.value = value.toString().toArray()
                        case v: SqlBool =>
                            if (value == 0.0f64) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case v: SqlNullableBool =>
                            if (value == 0.0f64) {
                                v.value = false
                            } else {
                                v.value = true
                            }
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: DateTime => match (outer) {
                        case v: SqlDate => v.value = value
                        case v: SqlNullableDate => v.value = value
                        case v: SqlTime => v.value = value
                        case v: SqlNullableTime => v.value = value
                        case v: SqlTimeTz => v.value = value
                        case v: SqlNullableTimeTz => v.value = value
                        case v: SqlTimestamp => v.value = value
                        case v: SqlNullableTimestamp => v.value = value
                        case v: SqlVarchar => v.value = value.format("yyyy-MM-dd HH:mm:ss.SSO")
                        case v: SqlNullableVarchar => v.value = value.format("yyyy-MM-dd HH:mm:ss.SSO")
                        case v: SqlChar => v.value = value.format("yyyy-MM-dd HH:mm:ss.SSO")
                        case v: SqlNullableChar => v.value = value.format("yyyy-MM-dd HH:mm:ss.SSO")
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray()
                        case v: SqlNullableBinary => v.value = value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray()
                        case v: SqlVarBinary => v.value = value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray()
                        case v: SqlNullableVarBinary => v.value = value.format("yyyy-MM-dd HH:mm:ss.SSO").toArray()
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case value: Duration => match (outer) {
                        case v: SqlInterval => v.value = value
                        case v: SqlNullableInterval => v.value = value
                        case v: SqlVarchar => v.value = value.toString()
                        case v: SqlNullableVarchar => v.value = value.toString()
                        case v: SqlChar => v.value = value.toString()
                        case v: SqlNullableChar => v.value = value.toString()
                        case v: SqlClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableClob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlNullableBlob =>
                            var bas = ByteBuffer()
                            bas.write(value.toString().toArray())
                            v.value = bas
                        case v: SqlBinary => v.value = value.toString().toArray()
                        case v: SqlNullableBinary => v.value = value.toString().toArray()
                        case v: SqlVarBinary => v.value = value.toString().toArray()
                        case v: SqlNullableVarBinary => v.value = value.toString().toArray()
                        case _ => throw SqlException(
                            "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                    }
                    case _ => throw SqlException(
                        "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
                }
            // 不知道的类型直接通过string来解析
            case _ => match (outer) {
                case v: SqlArray<?Bool> => v.value = getSqlArrayValue<Bool>(dfval, fd.fmtCode)
                case v: SqlArray<?Float32> => v.value = getSqlArrayValue<Float32>(dfval, fd.fmtCode)
                case v: SqlArray<?Float64> => v.value = getSqlArrayValue<Float64>(dfval, fd.fmtCode)
                case v: SqlArray<?Int8> => v.value = getSqlArrayValue<Int8>(dfval, fd.fmtCode)
                case v: SqlArray<?Int16> => v.value = getSqlArrayValue<Int16>(dfval, fd.fmtCode)
                case v: SqlArray<?Int32> => v.value = getSqlArrayValue<Int32>(dfval, fd.fmtCode)
                case v: SqlArray<?Int64> => v.value = getSqlArrayValue<Int64>(dfval, fd.fmtCode)
                case v: SqlArray<?String> => v.value = getSqlArrayValue<String>(dfval, fd.fmtCode)
                case v: SqlArray<?Array<UInt8>> => v.value = getSqlArrayValue<Array<UInt8>>(dfval, fd.fmtCode)
                case v: SqlArray<?DateTime> => v.value = getSqlArrayValue<DateTime>(dfval, fd.fmtCode)
                case v: SqlChar => v.value = bytesToString(dfval)
                case v: SqlNullableChar => v.value = bytesToString(dfval)
                case v: SqlVarchar => v.value = bytesToString(dfval)
                case v: SqlNullableVarchar => v.value = bytesToString(dfval)
                case v: SqlClob =>
                    var bas = ByteBuffer()
                    bas.write(dfval.toArray())
                    v.value = bas
                case v: SqlNullableClob =>
                    var bas = ByteBuffer()
                    bas.write(dfval.toArray())
                    v.value = bas
                case v: SqlBinary => v.value = dfval
                case v: SqlNullableBinary => v.value = dfval
                case v: SqlVarBinary => v.value = dfval
                case v: SqlNullableVarBinary => v.value = dfval
                case v: SqlBlob =>
                    var bas = ByteBuffer()
                    bas.write(dfval.toArray())
                    v.value = bas
                case v: SqlNullableBlob =>
                    var bas = ByteBuffer()
                    bas.write(dfval.toArray())
                    v.value = bas
                case v: SqlBool => v.value = parseBool(bytesToString(dfval).trimAscii())
                case v: SqlNullableBool => v.value = parseBool(bytesToString(dfval).trimAscii())
                case v: SqlByte => v.value = Int8.parse(bytesToString(dfval).trimAscii())
                case v: SqlNullableByte => v.value = Int8.parse(bytesToString(dfval).trimAscii())
                case v: SqlSmallInt => v.value = Int16.parse(bytesToString(dfval).trimAscii())
                case v: SqlNullableSmallInt => v.value = Int16.parse(bytesToString(dfval).trimAscii())
                case v: SqlInteger => v.value = Int32.parse(bytesToString(dfval).trimAscii())
                case v: SqlNullableInteger => v.value = Int32.parse(bytesToString(dfval).trimAscii())
                case v: SqlBigInt => v.value = Int64.parse(bytesToString(dfval).trimAscii())
                case v: SqlNullableBigInt => v.value = Int64.parse(bytesToString(dfval).trimAscii())
                case v: SqlReal => v.value = Float32.parse(bytesToString(dfval).trimAscii())
                case v: SqlNullableReal => v.value = Float32.parse(bytesToString(dfval).trimAscii())
                case v: SqlDouble => v.value = Float64.parse(bytesToString(dfval).trimAscii())
                case v: SqlNullableDouble => v.value = Float64.parse(bytesToString(dfval).trimAscii())
                case v: SqlDate => v.value = bytesToDateTime(dfval)
                case v: SqlNullableDate => v.value = bytesToDateTime(dfval)
                case v: SqlTime => v.value = bytesToDateTime(dfval)
                case v: SqlNullableTime => v.value = bytesToDateTime(dfval)
                case v: SqlTimeTz => v.value = bytesToDateTime(dfval)
                case v: SqlNullableTimeTz => v.value = bytesToDateTime(dfval)
                case v: SqlTimestamp => v.value = bytesToDateTime(dfval)
                case v: SqlNullableTimestamp => v.value = bytesToDateTime(dfval)
                case v: SqlInterval => v.value = parseDurationStr(bytesToString(dfval))
                case v: SqlNullableInterval => v.value = parseDurationStr(bytesToString(dfval))
                case _ => throw SqlException(
                    "not supported type ${outer.name} of param ${paramindex} and the column is ${fd.name}")
            }
        }
    }

    func convertBlob(u8arr: Array<UInt8>): Array<UInt8> {
        var ret = Array<UInt8>(u8arr.size / 2, repeat: 0u8)
        var index = 0
        var value = 0u8
        for (u8 in u8arr) {
            value = convertByte(u8) | (value << 4)
            index++
            if (index % 2 == 0) {
                ret[index / 2 - 1] = value
            }
        }
        return ret
    }

    func convertBytea(u8arr: Array<UInt8>): Array<UInt8> {
        var ret = Array<UInt8>((u8arr.size - 2) / 2, repeat: 0u8)
        var index = 0
        var value = 0u8
        if (u8arr.size > 2) {
            for (u8 in u8arr[2..]) {
                value = convertByte(u8) | (value << 4)
                index++
                if (index % 2 == 0) {
                    ret[index / 2 - 1] = value
                }
            }
        }
        return ret
    }

    func convertByte(u8: UInt8): UInt8 {
        match (u8) {
            case b'0' => return 0
            case b'1' => return 1
            case b'2' => return 2
            case b'3' => return 3
            case b'4' => return 4
            case b'5' => return 5
            case b'6' => return 6
            case b'7' => return 7
            case b'8' => return 8
            case b'9' => return 9
            case b'A' => return 10u8
            case b'B' => return 11u8
            case b'C' => return 12u8
            case b'D' => return 13u8
            case b'E' => return 14u8
            case b'F' => return 15u8
            case b'a' => return 10u8
            case b'b' => return 11u8
            case b'c' => return 12u8
            case b'd' => return 13u8
            case b'e' => return 14u8
            case b'f' => return 15u8
            case _ => return u8
        }
    }

    func parseBool(str: String): Bool {
        var ret = false
        try {
            ret = Bool.parse(str.trimAscii())
        } catch (ex: Exception) {
            if (str == "1") {
                ret = true
            } else if (str == "0") {
                ret = false
            } else {
                throw ex
            }
        }
        return ret
    }

    func parseDurationStr(str: String): Duration {
        try {
            return parseDurationStr1(str)
        } catch (ex: Exception) {
        }
        try {
            return parseDurationStr2(str)
        } catch (ex: Exception) {
        }
        throw Exception("cannot parse duration string: ${str}")
    }

    func parseDurationStr1(str: String): Duration {
        // 格式: XXX year(s) XXX mon(s) XXX day(s) HH:mm:ss
        var ret = Duration.second * 0
        try {
            // year
            let yearsStr = "years"
            let yearStr = "year"
            var year = 0
            var yearsIndexOption = str.indexOf(yearsStr)
            var yearsIndex = -1
            var shortstr = false
            match (yearsIndexOption) {
                case Some(v) => yearsIndex = v
                case None => ()
            }
            if (yearsIndex == -1) {
                yearsIndexOption = str.indexOf(yearStr)
                match (yearsIndexOption) {
                    case Some(v) =>
                        shortstr = true
                        yearsIndex = v
                    case None => ()
                }
            }
            var tmpstr = str
            if (yearsIndex != -1) {
                year = Int64.parse(str[0..Int64(yearsIndex)].trimAscii())
                if (shortstr) {
                    tmpstr = str[Int64(yearsIndex + yearStr.size)..]
                } else {
                    tmpstr = str[Int64(yearsIndex + yearsStr.size)..]
                }
            }

            // month
            let monthsStr = "mons"
            let monthStr = "mon"
            var month = 0
            var monthsIndexOption = tmpstr.indexOf(monthsStr)
            var monthsIndex = -1
            shortstr = false
            match (monthsIndexOption) {
                case Some(v) => monthsIndex = v
                case None => ()
            }
            if (monthsIndex == -1) {
                monthsIndexOption = tmpstr.indexOf(monthStr)
                match (monthsIndexOption) {
                    case Some(v) =>
                        shortstr = true
                        monthsIndex = v
                    case None => ()
                }
            }
            var tmpstr2 = tmpstr
            if (monthsIndex != -1) {
                month = Int64.parse(tmpstr[0..Int64(monthsIndex)].trimAscii())
                if (shortstr) {
                    tmpstr2 = tmpstr[Int64(monthsIndex + monthStr.size)..]
                } else {
                    tmpstr2 = tmpstr[Int64(monthsIndex + monthsStr.size)..]
                }
            }

            // day
            tmpstr2 = tmpstr2.trimAscii()
            let daysStr = "days"
            let dayStr = "day"
            var daysIndexOption = tmpstr2.indexOf(daysStr)
            var daysIndex = -1
            shortstr = false
            match (daysIndexOption) {
                case Some(v) => daysIndex = v
                case None => ()
            }
            if (daysIndex == -1) {
                daysIndexOption = tmpstr2.indexOf(dayStr)
                match (daysIndexOption) {
                    case Some(v) =>
                        shortstr = true
                        daysIndex = v
                    case None => ()
                }
            }

            // time
            if (daysIndex == -1) {
                if (tmpstr2.size > 0) {
                    var time = DateTime.parse("2000-01-01 ${tmpstr2.trimAscii()}", "yyyy-MM-dd HH:mm:ss")
                    ret = Duration.hour * time.hour + Duration.minute * time.minute + Duration.second * time.second
                }
            } else {
                let days = Int64.parse(tmpstr2[0..Int64(daysIndex)].trimAscii())
                var timestr = ""
                if (shortstr) {
                    timestr = tmpstr2[daysIndex + dayStr.size..tmpstr2.size].trimAscii()
                } else {
                    timestr = tmpstr2[daysIndex + daysStr.size..tmpstr2.size].trimAscii()
                }
                if (timestr.size > 0) {
                    var time = DateTime.parse("2000-01-01 ${timestr}", "yyyy-MM-dd HH:mm:ss")
                    ret = Duration.day * days + Duration.hour * time.hour + Duration.minute * time.minute +
                        Duration.second * time.second
                } else {
                    ret = Duration.day * days
                }
            }

            // 没找到ISO-8601中一年几天和一月几天的描述，暂时以一年365天、一个月30天来计算
            ret += year * 365 * Duration.day + month * 30 * Duration.day
        } catch (ex: Exception) {
            logger.debug(ex.toString())
            throw SqlException("cannot parse duration ${str}: ${ex.toString()}")
        }
        return ret
    }

    func parseDurationStr2(str: String): Duration {
        // 格式: Pyear-month-dayThour:minute:second
        var ret = Duration.second
        try {
            let pStr = "P"
            var pIndexOption = str.indexOf(pStr)
            var pIndex = -1
            match (pIndexOption) {
                case Some(v) => pIndex = v
                case None => ()
            }
            let tStr = "T"
            var tIndexOption = str.indexOf(tStr)
            var tIndex = -1
            match (tIndexOption) {
                case Some(v) => tIndex = v
                case None => ()
            }
            if ((pIndex == -1) && (tIndex == -1)) {
                throw SqlException("the format is not a PX-X-XTX:X:X interval format")
            }
            var year = 0i32
            var month = 0i32
            var day = 0i32
            var hour = 0i32
            var minute = 0i32
            var second = 0i32
            if (pIndex != -1) {
                var ymd = str
                if (tIndex != -1) {
                    ymd = ymd[0..Int64(tIndex)]
                }
                ymd = ymd[Int64(pIndex + 1)..].trimAscii()
                var ymdarr = ymd.split("-", 3)
                if (ymdarr.size > 0) {
                    year = Int32.parse(ymdarr[0].trimAscii())
                }
                if (ymdarr.size > 1) {
                    month = Int32.parse(ymdarr[1].trimAscii())
                }
                if (ymdarr.size > 2) {
                    day = Int32.parse(ymdarr[2].trimAscii())
                }
            }
            if (tIndex != -1) {
                var hms = str[Int64(tIndex + 1)..].trimAscii()
                var hmsarr = hms.split(":", 3)
                if (hmsarr.size > 0) {
                    hour = Int32.parse(hmsarr[0].trimAscii())
                }
                if (hmsarr.size > 1) {
                    minute = Int32.parse(hmsarr[1].trimAscii())
                }
                if (hmsarr.size > 2) {
                    second = Int32.parse(hmsarr[2].trimAscii())
                }
            }
            // 没找到ISO-8601中一年几天和一月几天的描述，暂时以一年365天、一个月30天来计算
            ret = Duration.day * Int64(year) * 365 + Duration.day * Int64(month) * 30 + Duration.day * Int64(day) +
                Duration.hour * Int64(hour) + Duration.minute * Int64(minute) + Duration.second * Int64(second)
        } catch (ex: Exception) {
            logger.debug(ex.toString())
            throw SqlException("cannot parse duration ${str}: ${ex.toString()}")
        }
        return ret
    }
}
