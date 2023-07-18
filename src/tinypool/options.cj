package tinypool

public struct Options<T> {
    let maxIdleSize: Int32
    let maxSize: Int32
    let idleTimeout: Duration
    let maxLifeTime: Duration
    let keepAliveTime: Duration
    let constructor: () -> Option<T>
    let destructor: (T) -> Option<Unit>
    public init(
        maxIdleEntry: Int32,
        maxSize: Int32,
        maxIdleTime: Duration,
        maxLifeTime: Duration,
        keepAliveTime: Duration,
        constructor: () -> Option<T>,
        destructor: (T) -> Option<Unit>
    ) {
        this.maxIdleSize = maxIdleEntry
        this.maxSize = maxSize
        this.idleTimeout = maxIdleTime
        this.maxLifeTime = maxLifeTime
        this.keepAliveTime = keepAliveTime
        this.constructor = constructor
        this.destructor = destructor
    }
}
