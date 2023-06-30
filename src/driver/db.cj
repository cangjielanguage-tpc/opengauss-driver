package driver

import num.*
import netx.*

public class PGDB <: Datasource {
    var tlscfg = Option<TlsClientConfig>.None
    var config = Config()
    public init(config: Config) {
        this.config = config
    }
    public func setTlsConfig(tlscfg: TlsClientConfig) {
        this.tlscfg = tlscfg
    }
    public func setOption(key: String, value: String) {}

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return true
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {}

    /*
     * 尝试连通数据库。如果失败会抛出异常
     */
    public func ping(): Unit {
        return
    }

    /*
     * 返回一个可用的连接
     * 返回值 Connection - 数据库连接实例
     */
    public func connect(): Connection {
        let pgConn = pgconn.connect(config)
        return PGConnection(pgConn)
    }
}
