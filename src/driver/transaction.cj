package driver

public class PGTransaction <: Transaction {
    private var _isoLevel = TransactionIsoLevel.Default
    public mut prop isoLevel: TransactionIsoLevel {
        get() {
            _isoLevel
        }
        set(v) {
            _isoLevel = v
        }
    }
    var _accessMode = TransactionAccessMode.ReadWrite
    public mut prop accessMode: TransactionAccessMode {
        get() {
            _accessMode
        }
        set(v) {
            _accessMode = v
        }
    }
    var _deferrableMode = TransactionDeferrableMode.NotDeferrable
    public mut prop deferrableMode: TransactionDeferrableMode {
        get() {
            _deferrableMode
        }
        set(v) {
            _deferrableMode = v
        }
    }

    public func begin(): Unit {}

    public func commit(): Unit {}

    public func rollback(): Unit {}

    public func save(savePointName: String): Unit {}

    public func rollback(savepointName: String): Unit {}

    public func release(savePointName: String): Unit {}
}
