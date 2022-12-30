package driver

public class RowsAffected <: UpdateResult {
    var rowCount_ = 0
    let lastInsertId_: Int64
    public init(rowCount: Int64, lastInsertId: Int64) {
        this.rowCount_ = rowCount
        this.lastInsertId_ = lastInsertId
    }

    /*
     * 执行 Insert、Update、Delete 语句影响的行数
     */
    public prop let rowCount: Int64 {
        get() {
            return rowCount_
        }
    }

    /*
     * 执行 Insert 语句自动生成的最后 row ID，如果不支持则为 0
     */
    public prop let lastInsertId: Int64 {
        get() {
            return lastInsertId_
        }
    }
}
