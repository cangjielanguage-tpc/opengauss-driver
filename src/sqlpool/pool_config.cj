package sqlpool

public struct PoolConfig {
    let maxIdleEntry: Int32
    let maxSize: Int32
    let maxIdleTime: Duration
    let maxLifeTime: Duration
    let checkFreq: Duration
    public init(
        maxIdleSize: Int32,
        maxSize: Int32,
        idleTimeout: Duration,
        maxLifeTime: Duration,
        keepaliveTime: Duration
    ) {
        this.maxIdleEntry = maxIdleSize
        this.maxSize = maxSize
        this.maxIdleTime = idleTimeout
        this.maxLifeTime = maxLifeTime
        this.checkFreq = keepaliveTime
    }
}
