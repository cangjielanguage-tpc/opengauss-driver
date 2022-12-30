package sqlpool

from std import time.*
from std import sql.*
from std import sync.*
from std import log.*
import tinypool.*
import slog.*

let logger = slog.Default()

public class PooledDatabase <: Database {
    let defaultMaxIdleTimeout = Duration.minute(10)
    let defaultMaxLifetime = Duration.minute(30)
    let defaultConnTimeout = Duration.second(30)
    let defaultHealthCheckPeriod = Duration.minute(1)
    let defaultMaxConns = 2i32
    let defaultMinIdleConns = 0i32

    var pool: TinyPool<Connection>

    var database: Database

    public init(database: Database) {
        this.database = database
        func newConn(): Option<Connection> {
            var conn = database.connect()
            return conn
        }
        func closeConn(conn: Connection): Option<Unit> {
            conn.close()
        }
        var opt = Options<Connection>(minIdleConn_, maxConn_, idleTimeout_, healthCheckPeriod_, newConn, closeConn)
        pool = TinyPool<Connection>(opt)
    }

    var idleTimeout_ = defaultMaxIdleTimeout
    public prop var idleTimeout: time.Duration {
        get() {
            idleTimeout_
        }
        set(value) {
            idleTimeout_ = value
        }
    }

    var maxLifeTime_ = defaultMaxLifetime
    public prop var maxLifeTime: time.Duration {
        get() {
            maxLifeTime_
        }
        set(value) {
            maxLifeTime_ = value
        }
    }

    var connTimeout_ = defaultConnTimeout
    public prop var connTimeout: time.Duration {
        get() {
            connTimeout_
        }
        set(value) {
            connTimeout_ = value
        }
    }

    var healthCheckPeriod_ = defaultHealthCheckPeriod
    public prop var healthCheckPeriod: time.Duration {
        get() {
            healthCheckPeriod_
        }
        set(value) {
            healthCheckPeriod_ = value
        }
    }

    var maxConn_ = defaultMaxConns
    public prop var maxConn: Int32 {
        get() {
            maxConn_
        }
        set(value) {
            maxConn_ = value
        }
    }

    var minIdleConn_ = defaultMinIdleConns
    public prop var minIdleConn: Int32 {
        get() {
            minIdleConn_
        }
        set(value) {
            minIdleConn_ = value
        }
    }

    var idleConns_ = AtomicInt64(0)
    public prop let idleConns: Int64 {
        get() {
            idleConns_.load()
        }
    }

    var openConns_ = AtomicInt64(0)
    public prop let openConns: Int64 {
        get() {
            openConns_.load()
        }
    }

    var usedConn_ = AtomicInt64(0)
    public prop let usedConn: Int64 {
        get() {
            usedConn_.load()
        }
    }

    public func closeAllConn(): Unit {}

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return database.isClosed()
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {
        database.close()
        logger.debug("in PooledDatabase.close")
    }

    /*
     * 尝试连通数据库。如果失败会抛出异常
     */
    public func ping(): Unit {
        logger.debug("in PooledDatabase.ping")
        try (conn = connect()) {
            try (stmt = conn.prepareStmt(";")) {
                stmt.execute()
            }
        }
        return
    }

    /*
     * 返回一个可用的连接
     * 返回值 Connection - 数据库连接实例
     */
    public func connect(): Connection {
        logger.debug("enter PooledDatabase.connect")
        var item = pool.acquire(0)
        match (item) {
            case Some(entry) => return ProxyConnection(entry.value, entry)
            case None => throw SqlException("can not acquire conn")
        }
    }
}
