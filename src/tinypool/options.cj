package tinypool

public struct Options<T> {
    let maxIdleEntry: Int32
    let maxSize: Int32
    let maxIdleTime: Duration
    let maxLifeTime: Duration
    let checkFreq: Duration
    let constructor: () -> Option<T>
    let destructor: (T) -> Option<Unit>
    public init(
        maxIdleEntry: Int32,
        maxSize: Int32,
        maxIdleTime: Duration,
        maxLifeTime: Duration,
        checkFreq: Duration,
        constructor: () -> Option<T>,
        destructor: (T) -> Option<Unit>
    ) {
        this.maxIdleEntry = maxIdleEntry
        this.maxSize = maxSize
        this.maxIdleTime = maxIdleTime
        this.maxLifeTime = maxLifeTime
        this.checkFreq = checkFreq
        this.constructor = constructor
        this.destructor = destructor
    }
}
