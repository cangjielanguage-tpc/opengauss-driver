package sqlpool

public struct PoolConfig {
    let maxIdleSize: Int32
    let maxSize: Int32
    let idleTimeout: Duration
    let maxLifeTime: Duration
    let keepAliveTime: Duration
    public init(
        maxIdleSize: Int32,
        maxSize: Int32,
        idleTimeout: Duration,
        maxLifeTime: Duration,
        keepAliveTime: Duration
    ) {
        this.maxIdleSize = maxIdleSize
        this.maxSize = maxSize
        this.idleTimeout = idleTimeout
        this.maxLifeTime = maxLifeTime
        this.keepAliveTime = keepAliveTime
    }
}
