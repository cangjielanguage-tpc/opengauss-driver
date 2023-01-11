package sqlpool

from std import random.Random
from std import sql.*

public class ProxyConnection <: Connection {
    var delegate: Connection
    var poolEntry: Entry<Connection>
    let objId: UInt64

    public init(conn: Connection, poolEntry: Entry<Connection>) {
        this.delegate = conn
        this.poolEntry = poolEntry
        let rnd = Random()
        rnd.setSeed(UInt64(Time.now().unixTimeStamp().milliseconds()))
        objId = rnd.nextUInt64()
    }

    public func discard() {
        delegate.close()
    }

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return delegate.isClosed()
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {
        logger.debug("entry ProxyConnection close ${objId}")
        delegate.rollback()
        poolEntry.release()
    }

    /*
     * 通过传入的 sql 语句，返回一个预执行的 Statement 对象实例
     * 参数 sql - 预执行的 sql 语句
     * 返回值 Statement - 一个可以执行 sql 语句的实例对象
     */
    public func prepareStmt(sql: String): Statement {
        return delegate.prepareStmt(sql)
    }

    /*
       30.2.4 interface Statement
       接口 Statement ，sql 语句预执行接口，它绑定了一个 Connection , 继承该接口的 class、interface、
       struct 也需要遵守该接口中函数的入参及返回值定义。
     * 开始事务
     */
    public func beginTx(): Unit {
        delegate.beginTx()
    }

    /*
     * 提交事务，会结束当前事务
     */
    public func commit(): Unit {
        delegate.commit()
    }

    /*
     * 回滚事务，会结束当前事务
     */
    public func rollback(): Unit {
        delegate.rollback()
    }
}
