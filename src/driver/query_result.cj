package driver

from std import convert.*
import utils.formatTS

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
        ci._typename = oid2typename(fd.datatypeOid)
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
            this.close()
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
            case 16 | 1000 =>
                let value = match (df.val[0]) {
                    case b't' => true
                    case b'f' => false
                    case _ => throw SqlException("invalid oid 16 value: ${df.val}")
                }
                match (outer) {
                    case v: SqlBool => v.value = value
                    case v: SqlNullableBool => v.value = value
                    case _ => ()
                }
            case 21 =>
                let value = if (fd.fmtCode == 0) {
                    let istr = String.fromUtf8(df.val)
                    Int16.parse(istr)
                } else {
                    match (df.valLen) {
                        case 1 => Int16(df.val[0])
                        case 2 => Int16.from_be(df.val)
                        case _ => throw SqlException("invalid length( ${df.valLen}) for oid 21")
                    }
                }
                match (outer) {
                    case v: SqlSmallInt => v.value = value
                    case v: SqlNullableSmallInt => v.value = value
                    case _ => ()
                }
            case 23 =>
                let value = if (fd.fmtCode == 0) {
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
                match (outer) {
                    case v: SqlInteger => v.value = value
                    case v: SqlNullableInteger => v.value = value
                    case _ => ()
                }
            case 20 =>
                let value = if (fd.fmtCode == 0) {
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
                match (outer) {
                    case v: SqlBigInt => v.value = value
                    case v: SqlNullableBigInt => v.value = value
                    case _ => ()
                }
            case 700 =>
                let value = if (fd.fmtCode == 0) {
                    let istr = String.fromUtf8(df.val)
                    Float32.parse(istr)
                } else {
                    Float32FromBits(UInt32.from_be(df.val))
                }
                match (outer) {
                    case v: SqlReal => v.value = value
                    case v: SqlNullableReal => v.value = value
                    case _ => ()
                }
            case 701 =>
                let value = if (fd.fmtCode == 0) {
                    let istr = String.fromUtf8(df.val)
                    Float64.parse(istr)
                } else {
                    Float64FromBits(UInt64.from_be(df.val))
                }
                match (outer) {
                    case v: SqlDouble => v.value = value
                    case v: SqlNullableDouble => v.value = value
                    case _ => ()
                }
            case 1005 | 1007 | 1016 =>
                let ah = ArrayHeader()
                var rp = ah.decode(df.val)
                let elementCount = cardinality(ah.dimensions)
                let elems = ArrayList<?Int64>()
                for (i in 0..elementCount) {
                    let elemLen = Int64(Int32.from_be(df.val[rp..]))
                    rp += 4
                    if (elemLen >= 0) {
                        let elem = match (elemLen) {
                            case 1 => Int64(df.val[rp])
                            case 2 => Int64(Int16.from_be(df.val[rp..rp + elemLen]))
                            case 4 => Int64(Int32.from_be(df.val[rp..rp + elemLen]))
                            case 8 => Int64.from_be(df.val[rp..rp + elemLen])
                            case _ => throw SqlException("invalid length(${elemLen}) for oid(${fd.datatypeOid})")
                        }
                        rp += elemLen
                        elems.append(elem)
                    } else {
                        elems.append(None)
                    }
                }
                match (outer) {
                    case v: SqlArray<?Int64> =>
                        v.value = elems.toArray()
                        v.dimension = ah.numDims
                    case _ => ()
                }
            case 1009 | 1015 =>
                let ah = ArrayHeader()
                var rp = ah.decode(df.val)
                let elementCount = cardinality(ah.dimensions)
                let elems = ArrayList<?String>()
                for (i in 0..elementCount) {
                    let elemLen = Int64(Int32.from_be(df.val[rp..]))
                    rp += 4
                    if (elemLen >= 0) {
                        let elem = String.fromUtf8(df.val[rp..rp + elemLen])
                        rp += elemLen
                        elems.append(elem)
                    } else {
                        elems.append(None)
                    }
                }
                match (outer) {
                    case v: SqlArray<?String> =>
                        v.value = elems.toArray()
                        v.dimension = ah.numDims
                    case _ => ()
                }
            case 18 | 1043 | 25 | 114 | 142 | 143 | 199 =>
                match (outer) {
                    case v: SqlChar => v.value = String.fromUtf8(df.val)
                    case v: SqlNullableChar => v.value = String.fromUtf8(df.val)
                    case v: SqlVarchar => v.value = String.fromUtf8(df.val)
                    case v: SqlNullableVarchar => v.value = String.fromUtf8(df.val)
                    case _ => ()
                }
            case 17 | 1001 =>
                match (outer) {
                    case v: SqlBinary => v.value = df.val
                    case v: SqlNullableBinary => v.value = df.val
                    case _ => ()
                }
            case 1082 | 1182 => // date
                let v = (outer as SqlDate ?? return)
            case 1083 | 1183 => // time
                let v = (outer as SqlTime ?? return)
            case 1266 | 1270 => // timetz
                let v = (outer as SqlTimeTz ?? return)
            case 1114 | 1115 =>
                if (fd.fmtCode == 1) {
                    // timestamp
                    let microsecSinceY2K = Int64.from_be(df.val)
                    let dt = match {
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
                    match (outer) {
                        case v: SqlTimestamp => v.value = dt
                        case v: SqlNullableTimestamp => v.value = dt
                        case _ => ()
                    }
                } else {
                    var dts = String.fromUtf8(df.val)
                    var bc = false
                    if (dts.endsWith(" BC")) {
                        dts = dts[..dts.size - 3]
                        bc = true
                    }
                    dts = formatTS(dts)
                    var dt: DateTime
                    for (dtfmt in pgTimestampFormats) {
                        try {
                            dt = DateTime.parse(dts, dtfmt)
                            if (bc) {
                                let year = -dt.year + 1
                                dt = DateTime.of(year: year, month: dt.month, dayOfMonth: dt.dayOfMonth, hour: dt.hour,
                                    minute: dt.minute, second: dt.second, nanosecond: dt.nanosecond, timeZone: dt.zone)
                            }
                            match (outer) {
                                case v: SqlTimestamp => v.value = dt
                                case v: SqlNullableTimestamp => v.value = dt
                                case _ => ()
                            }
                            return
                        } catch (e: Exception) {
                            continue
                        }
                    }
                    throw SqlException("cannot parse ${dts}")
                }

            case 1184 | 1185 =>
                // timestamptz
                if (fd.fmtCode == 1) {
                    let microsecSinceY2K = Int64.from_be(df.val)
                    let dt = match {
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
                    match (outer) {
                        case v: SqlTimestamp => v.value = dt
                        case v: SqlNullableTimestamp => v.value = dt
                        case _ => ()
                    }
                } else {
                    var dts = String.fromUtf8(df.val)
                    var bc = false
                    if (dts.endsWith(" BC")) {
                        dts = dts[..dts.size - 3]
                        bc = true
                    }
                    dts = formatTS(dts)
                    var dt: DateTime
                    for (dtfmt in pgTimestamptzFormats) {
                        try {
                            dt = DateTime.parse(dts, dtfmt)
                            if (bc) {
                                let year = -dt.year + 1
                                dt = DateTime.of(year: year, month: dt.month, dayOfMonth: dt.dayOfMonth, hour: dt.hour,
                                    minute: dt.minute, second: dt.second, nanosecond: dt.nanosecond, timeZone: dt.zone)
                            }
                            match (outer) {
                                case v: SqlTimestamp => v.value = dt
                                case v: SqlNullableTimestamp => v.value = dt
                                case _ => ()
                            }
                            return
                        } catch (e: Exception) {
                            continue
                        }
                    }
                    throw SqlException("cannot parse ${dts}")
                }
            case 1186 => // interval
                let v = (outer as SqlInterval ?? return)
            case _ => throw SqlException("not supported oid ${fd.datatypeOid}")
        }
    }
}
