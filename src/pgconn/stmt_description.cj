package pgconn

public class StmtDescription {
    public let name: String
    public let sql: String
    public var paramOIDs = Array<Int32>()
    public var fields = Array<FieldDescription>()
    public init(name: String, sql: String) {
        this.name = name
        this.sql = sql
    }
}
