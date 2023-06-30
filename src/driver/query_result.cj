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

    /*
     * 返回 SELECT 结果列个数
     */
    public prop columnInfos: Array<ColumnInfo> {
        get() {
            []
        }
    }

    /*
     * 向后移动一行，必须先调用一次 next 才能移动到第一行，第二次调用移动到第二行，依此类推。
     * 当返回 false 时结束。当是 false 时调用其它 get 函数会抛异常。
     * 返回值 Bool - 存在下一行则返回true，否则返回false
     */
    public func next(values: Array<SqlDbType>): Bool {
        return rr.nextRow()
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getBool(index: Int64): Option<Bool> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        match (df.val[0]) {
            case b't' => true
            case b'f' => false
            case _ => None
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getInt8(index: Int64): Option<Int8> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        if (rr.columns[index].fmtCode == 0) {
            let istr = String.fromUtf8(df.val)
            return Int8.tryParse(istr)
        } else {
            return Int8(df.val[0])
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getInt16(index: Int64): Option<Int16> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (rr.columns[index].fmtCode == 0) {
            let istr = String.fromUtf8(df.val)
            return Int16.tryParse(istr)
        } else {
            match (df.valLen) {
                case 1 => Int16(df.val[0])
                case 2 => Int16.from_be(df.val)
                case _ => return None
            }
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getInt32(index: Int64): Option<Int32> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (rr.columns[index].fmtCode == 0) {
            let istr = String.fromUtf8(df.val)
            return Int32.tryParse(istr)
        } else {
            match (df.valLen) {
                case 1 => Int32(df.val[0])
                case 2 => Int32(Int16.from_be(df.val))
                case 4 => Int32.from_be(df.val)
                case _ => return None
            }
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getInt64(index: Int64): Option<Int64> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (rr.columns[index].fmtCode == 0) {
            let istr = String.fromUtf8(df.val)
            return Int64.tryParse(istr)
        } else {
            match (df.valLen) {
                case 1 => Int64(df.val[0])
                case 2 => Int64(Int32(Int16.from_be(df.val)))
                case 4 => Int64(Int32.from_be(df.val))
                case 8 => Int64.from_be(df.val)
                case _ => return None
            }
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getUInt8(index: Int64): Option<UInt8> {
        match (getInt8(index)) {
            case Some(v) => UInt8(v)
            case _ => None
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getUInt16(index: Int64): Option<UInt16> {
        match (getInt16(index)) {
            case Some(v) => UInt16(v)
            case _ => None
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getUInt32(index: Int64): Option<UInt32> {
        match (getInt32(index)) {
            case Some(v) => UInt32(v)
            case _ => None
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getUInt64(index: Int64): Option<UInt64> {
        match (getInt64(index)) {
            case Some(v) => UInt64(v)
            case _ => None
        }
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getFloat16(index: Int64): Option<Float16> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        return Float16FromBits(UInt16.from_be(df.val))
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getFloat32(index: Int64): Option<Float32> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        return Float32FromBits(UInt32.from_be(df.val))
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getFloat64(index: Int64): Option<Float64> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        return Float64FromBits(UInt64.from_be(df.val))
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getChar(index: Int64): Option<Char> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        let (c, l) = Char.fromUtf8(df.val, 0)
        return c
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getString(index: Int64): Option<String> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        return String.fromUtf8(df.val)
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getBytes(index: Int64): Option<Array<Byte>> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        return df.val
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getStream(index: Int64): Option<InputStream> {
        return None
    }

    /*
     * 访问查询到的 next 指向的行结果，index 指 column 序号，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 get。None 表示 SQL NULL
     * 参数 index - 查询结果集的 column 序号
     * 返回值 Option - None 表示 SQL NULL
     */
    public func getTime(index: Int64): Option<time.DateTime> {
        let colValues = rr.values
        if (index >= colValues.size) {
            return None
        }
        let df = colValues[index]
        if (df.valLen == -1) {
            return None
        }
        let microsecFromUnixEpochToY2K = 946684800 * 1000000
        let negativeInfinityMicrosecondOffset = -9223372036854775808
        let infinityMicrosecondOffset = 9223372036854775807
        match (rr.columns[index].datatypeOid) {
            case 1114 =>
                if (rr.columns[index].fmtCode == 0) {
                    let ts = String.fromUtf8(df.val)
                    for (fmt in datetimeFormats) {
                        try {
                            let t = DateTime.parse(ts, fmt)
                            return t
                        } catch (tpe: TimeParseException) {} catch (iobe: IndexOutOfBoundsException) {}
                    }
                    return DateTime.parse(ts, "yyyy-MM-dd HH:mm:ss.SS")
                } else {
                    let microsecSinceY2K = Int64.from_be(df.val)
                    match {
                        case microsecSinceY2K == infinityMicrosecondOffset => return None
                        case microsecSinceY2K == negativeInfinityMicrosecondOffset => return None
                        case _ =>
                            return DateTime.ofEpoch(
                                second: microsecFromUnixEpochToY2K / 1000000 + microsecSinceY2K / 1000000,
                                nanosecond: (microsecFromUnixEpochToY2K % 1000000 * 1000) +
                                    (microsecSinceY2K % 1000000 * 1000)
                            )
                    }
                }
            case 1184 =>
                if (rr.columns[index].fmtCode == 0) {
                    return DateTime.parse(formatTS(String.fromUtf8(df.val)), "yyyy-MM-dd HH:mm:ss.SSZ")
                } else {
                    let microsecSinceY2K = Int64.from_be(df.val)
                    match {
                        case microsecSinceY2K == infinityMicrosecondOffset => return None
                        case microsecSinceY2K == negativeInfinityMicrosecondOffset => return None
                        case _ =>
                            return DateTime.ofEpoch(
                                second: microsecFromUnixEpochToY2K / 1000000 + microsecSinceY2K / 1000000,
                                nanosecond: (microsecFromUnixEpochToY2K % 1000000 * 1000) +
                                    (microsecSinceY2K % 1000000 * 1000)
                            )
                    }
                }
            case _ => return None
        }
    }
    let datetimeFormats = [
        "yyyy-MM-dd",
        "HH:mm:ss",
        "HH:mm:ss.SS",
        "yyyy-MM-dd HH:mm:ss",
        "yyyy-MM-dd HH:mm:ss.SS",
        "yyyy-MM-dd HH:mm:ss.SSZ",
        "yyyy-MM-dd HH:mm:ssZZZZ",
        "yyyy-MM-dd HH:mm:ssSSZZZZ"
    ]
}
