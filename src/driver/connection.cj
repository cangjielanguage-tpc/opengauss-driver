package driver

from std import random.Random

public class PGConnection <: Connection {
    let objId: UInt64
    var closed = false
    let pgConn: PgConn

    public init(pgConn: PgConn) {
        let rnd = Random()
        rnd.setSeed(UInt64(Time.now().unixTimeStamp().milliseconds()))
        objId = rnd.nextUInt64()
        logger.debug("PGConnection ${objId} created")
        this.pgConn = pgConn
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
        logger.debug("in PGConnection.close")
        closed = true
    }

    /*
     * 通过传入的 sql 语句，返回一个预执行的 Statement 对象实例
     * 参数 sql - 预执行的 sql 语句
     * 返回值 Statement - 一个可以执行 sql 语句的实例对象
     */
    public func prepareStmt(sql: String): Statement {
        let sd = pgConn.prepare(sql.trimAscii(), [])
        match (sd) {
            case Ok(v) =>
                var stmt = Stmt(v, pgConn)
                return stmt
            case Err(v) => throw SqlException(v.message)
        }
    }

    /*
       30.2.4 interface Statement
       接口 Statement ，sql 语句预执行接口，它绑定了一个 Connection , 继承该接口的 class、interface、
       struct 也需要遵守该接口中函数的入参及返回值定义。
     * 开始事务
     */
    public func beginTx(): Unit {}

    /*
     * 提交事务，会结束当前事务
     */
    public func commit(): Unit {}

    /*
     * 回滚事务，会结束当前事务
     */
    public func rollback(): Unit {
        logger.debug("in PGConnection.rollback")
    }
}
