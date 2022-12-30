package tinypool

public struct Options<T> {
    let minIdleEntry: Int32
    let maxSize: Int32
    let maxIdleTime: Duration
    let checkFreq: Duration
    let constructor: () -> Option<T>
    let destructor: (T) -> Option<Unit>
    public init(
        minIdleEntry: Int32,
        maxSize: Int32,
        maxIdleTime: Duration,
        checkFreq: Duration,
        constructor: () -> Option<T>,
        destructor: (T) -> Option<Unit>
    ) {
        this.minIdleEntry = minIdleEntry
        this.maxSize = maxSize
        this.maxIdleTime = maxIdleTime
        this.checkFreq = checkFreq
        this.constructor = constructor
        this.destructor = destructor
    }
}
