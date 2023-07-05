package sqlpool

public struct PoolConfig {
    let maxIdleEntry: Int32
    let maxSize: Int32
    let maxIdleTime: Duration
    let maxLifeTime: Duration
    let checkFreq: Duration
    public init(
        maxIdleEntry: Int32,
        maxSize: Int32,
        maxIdleTime: Duration,
        maxLifeTime: Duration,
        checkFreq: Duration
    ) {
        this.maxIdleEntry = maxIdleEntry
        this.maxSize = maxSize
        this.maxIdleTime = maxIdleTime
        this.maxLifeTime = maxLifeTime
        this.checkFreq = checkFreq   
    }
}