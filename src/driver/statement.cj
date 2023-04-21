package driver

from std import io.*
from std import time.*
from std import format.*

public class Stmt <: Statement {
    let stDesc: StmtDescription
    let cn: PgConn
    var values: Array<BindParameter>
    var closed = false

    public init(stDesc: StmtDescription, cn: PgConn) {
        this.stDesc = stDesc
        this.cn = cn
        values = Array<BindParameter>(stDesc.paramOIDs.size, item: unsafe { zeroValue<BindParameter>() })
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

    /*
     * 预执行 sql 语句中，占位的参数个数
     */
    public prop let parameterCount: Int64 {
        get() {
            return 0
        }
    }
    func grow(n: Int64) {
        let oldCap = values.size
        if (n <= oldCap) {
            return
        }
        var newCap = n
        let newArr = Array<BindParameter>(newCap, item: unsafe { zeroValue<BindParameter>() })
        if (oldCap > 0) {
            values.copyTo(newArr, 0, 0, oldCap)
        }
        values = newArr
    }

    /*
     * 执行 sql 语句，得到执行结果
     * 返回值 ExecuteResult - 一个包含了执行结果的枚举类型。
     */
    public func execute(): ExecuteResult {
        let sql = stDesc.sql.toAsciiUpper()
        if (sql.startsWith("SELECT") || sql.startsWith("FETCH")) {
            return Query(query())
        } else {
            return Update(exec())
        }
    }

    public func exec(): UpdateResult {
        var lastInsertId = 0
        let rr = cn.execPrepared(stDesc, values)
        let (cmdtag, err) = rr.close()
        if (err != "") {
            throw SqlException(err)
        }
        if (rr.values.size == 1) {
            let df = rr.values[0]
            lastInsertId = Int64.parse(String.fromUtf8(df.val))
        }
        var ra = RowsAffected(rr.rows(), lastInsertId)
        return ra
    }

    public func query(): QueryResult {
        let rr = cn.execPrepared(stDesc, values)
        var qa = Rows(rr)
        return qa
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setBool(index: Int64, value: Option<Bool>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val: Array<UInt8>
                if (v) {
                    val = b"true"
                } else {
                    val = b"false"
                }
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setInt8(index: Int64, value: Option<Int8>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let len: Int32 = 1
                bp = BindParameter(len, [UInt8(v)])
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setInt16(index: Int64, value: Option<Int16>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setInt32(index: Int64, value: Option<Int32>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setInt64(index: Int64, value: Option<Int64>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setUInt8(index: Int64, value: Option<UInt8>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = [v]
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setUInt16(index: Int64, value: Option<UInt16>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setUInt32(index: Int64, value: Option<UInt32>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setUInt64(index: Int64, value: Option<UInt64>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = v.to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setFloat16(index: Int64, value: Option<Float16>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = Float16Bits(v).to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setFloat32(index: Int64, value: Option<Float32>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = Float32Bits(v).to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setFloat64(index: Int64, value: Option<Float64>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = Float64Bits(v).to_be_bytes()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setChar(index: Int64, value: Option<Char>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let len: Int32 = Int32(Char.utf8Size(v))
                let val = Array<UInt8>(3, item: 0)
                Char.intoUtf8Array(v, val, 0)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setString(index: Int64, value: Option<String>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = v.toUtf8Array()
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setBytes(index: Int64, value: Option<Array<Byte>>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let val = v
                let len: Int32 = Int32(val.size)
                bp = BindParameter(len, val)
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setStream(index: Int64, value: Option<InputStream>): Unit {}

    /*
     * 绑定参数，index 从 0 开始，当 index 不存在会抛异常
     * 可以对同一个位置重复 set，后值会覆盖前值
     * value 如果是 None 表示 SQL NULL
     * 参数 index - 参数所处的位置 index
     * 参数 value - 绑定指定下标位置的值，是一个 Option 类型。
                                                                                      如果存在该值，将会绑定该值，如果不存在该值，
                                                                                      绑定 SQL NULL
     */
    public func setTime(index: Int64, value: Option<time.Time>): Unit {
        let bp: BindParameter
        match (value) {
            case Some(v) =>
                let msecSinceUnixEpoch: Int64 = v.unixTimeStamp().seconds() * 1000000
                    + v.nanosecond() / 1000
                let msecSinceY2K: Int64 = msecSinceUnixEpoch - 946684800 * 1000000
                bp = BindParameter(8, msecSinceY2K.to_be_bytes())
            case None => bp = BindParameter(-1, [])
        }
        grow(index + 1)
        this.values[index] = bp
    }
}
