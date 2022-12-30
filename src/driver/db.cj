package driver

import num.*
import netx.*

public class PGDB <: Database {
    var config = Config()
    public init(config: Config) {
        this.config = config
    }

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
    public func close(): Unit {
        logger.debug("in PGDB.close")
    }

    /*
     * 尝试连通数据库。如果失败会抛出异常
     */
    public func ping(): Unit {
        logger.debug("in PGDB.ping")
        return
    }

    /*
     * 返回一个可用的连接
     * 返回值 Connection - 数据库连接实例
     */
    public func connect(): Connection {
        logger.debug("in PGDB.connect")

        let ic: IConn = match (config.tlsconfig) {
            case Some(tlscfg) => TlsSocket(TCP, config.host, config.port, tlscfg)
            case None => Socket(TCP, config.host, config.port)
        }
        let pgConn = PgConn(ic, config)
        pgConn.startup()
        return PGConnection(pgConn)
    }
}
