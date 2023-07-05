package driver

import utils.formatTS

public class Rows <: QueryResult {
    let rr: ResultReader
    public init(rr: ResultReader) {
        this.rr = rr
    }

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return rr.isClosed()
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {
        rr.close()
    }
    func fd2column(fd: FieldDescription): ColumnInfo {
        var ci = PGColumn()
        var precision = Int64(fd.datatypeLen)
        var scale = 0
        if (fd.datatypeOid == 1700 || fd.datatypeOid == 1231) {
            var mod = fd.typeModifier - 4
            precision = Int64((mod >> 16) & 0xffff)
            scale = Int64(mod & 0xffff)
        }
        ci._name = fd.name
        ci._length = precision
        ci._scale = scale
        return ci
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
        if (rr.nextRow() == false) {
            return false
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
                case v: SqlNullableIntger => v.value = None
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
        }
        match (fd.datatypeOid) {
            case 16 =>
                let v = (outer as SqlBool ?? return)
                v.value = match (df.val[0]) {
                    case b't' => true
                    case b'f' => false
                    case _ => throw SqlException("invalid oid 16 value: ${df.val}")
                }
            case 21 =>
                let v = (outer as SqlSmallInt ?? return)
                v.value = if (fd.fmtCode == 0) {
                    let istr = String.fromUtf8(df.val)
                    Int16.parse(istr)
                } else {
                    match (df.valLen) {
                        case 1 => Int16(df.val[0])
                        case 2 => Int16.from_be(df.val)
                        case _ => throw SqlException("invalid length( ${df.valLen}) for oid 21")
                    }
                }
            case 23 =>
                let v = (outer as SqlIntger ?? return)
                v.value = if (fd.fmtCode == 0) {
                    let istr = String.fromUtf8(df.val)
                    Int32.parse(istr)
                } else {
                    match (df.valLen) {
                        case 1 => Int32(df.val[0])
                        case 2 => Int32(Int16.from_be(df.val))
                        case 4 => Int32.from_be(df.val)
                        case _ => throw SqlException("invalid length(${df.valLen}) for oid 23")
                    }
                }
            case 20 =>
                let v = (outer as SqlBigInt ?? return)
                v.value = if (fd.fmtCode == 0) {
                    let istr = String.fromUtf8(df.val)
                    Int64.parse(istr)
                } else {
                    match (df.valLen) {
                        case 1 => Int64(df.val[0])
                        case 2 => Int64(Int32(Int16.from_be(df.val)))
                        case 4 => Int64(Int32.from_be(df.val))
                        case 8 => Int64.from_be(df.val)
                        case _ => throw SqlException("invalid length(${df.valLen}) for oid 20")
                    }
                }
            case 700 =>
                let v = (outer as SqlReal ?? return)
                v.value = if (fd.fmtCode == 0) {
                    let istr = String.fromUtf8(df.val)
                    Float32.parse(istr)
                } else {
                    Float32FromBits(UInt32.from_be(df.val))
                }
            case 701 =>
                let v = (outer as SqlDouble ?? return)
                v.value = if (fd.fmtCode == 0) {
                    let istr = String.fromUtf8(df.val)
                    Float64.parse(istr)
                } else {
                    Float64FromBits(UInt64.from_be(df.val))
                }
            case 18 =>
                let v = (outer as SqlChar ?? return)
                v.value = String.fromUtf8(df.val)
            case 1043 | 25 | 114 | 142 =>
                let v = (outer as SqlVarchar ?? return)
                v.value = String.fromUtf8(df.val)
            case 17 =>
                let v = (outer as SqlBinary ?? return)
                v.value = df.val
            case 1082 => // date
                let v = (outer as SqlDate ?? return)
            case 1083 => // time
                let v = (outer as SqlTime ?? return)
            case 1266 => // timetz
                let v = (outer as SqlTimeTz ?? return)
            case 1114 =>
                // timestamp
                let v = (outer as SqlTimestamp ?? return)
                let microsecSinceY2K = Int64.from_be(df.val)
                v.value = match {
                    case microsecSinceY2K == infinityMicrosecondOffset => DateTime.fromUnixTimeStamp(Duration.Max)
                    case microsecSinceY2K == negativeInfinityMicrosecondOffset =>
                        DateTime.fromUnixTimeStamp(
                            Duration.Min
                        )
                    case _ =>
                        DateTime.ofEpoch(
                            second: microsecFromUnixEpochToY2K / 1000000 + microsecSinceY2K / 1000000,
                            nanosecond: (microsecFromUnixEpochToY2K % 1000000 * 1000) +
                                (microsecSinceY2K % 1000000 * 1000)
                        )
                }
            case 1184 =>
                // timestamptz
                let v = (outer as SqlTimestamp ?? return)
                let microsecSinceY2K = Int64.from_be(df.val)
                v.value = match {
                    case microsecSinceY2K == infinityMicrosecondOffset => DateTime.fromUnixTimeStamp(Duration.Max)
                    case microsecSinceY2K == negativeInfinityMicrosecondOffset =>
                        DateTime.fromUnixTimeStamp(
                            Duration.Min
                        )
                    case _ =>
                        DateTime.ofEpoch(
                            second: microsecFromUnixEpochToY2K / 1000000 + microsecSinceY2K / 1000000,
                            nanosecond: (microsecFromUnixEpochToY2K % 1000000 * 1000) +
                                (microsecSinceY2K % 1000000 * 1000)
                        )
                }
            case 1186 => // interval
                let v = (outer as SqlInterval ?? return)
            case _ => throw SqlException("not supported oid ${fd.datatypeOid}")
        }
    }
}
