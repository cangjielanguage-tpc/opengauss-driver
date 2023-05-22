package tinypool

from std import random.Random

public class Entry<T> {
    let EntryStatusConstructing = 1u8
    let EntryStatusIdle = 2u8
    let EntryStatusAcquired = 3u8
    let EntryStatusDestructing = 4u8

    let logger = slog.Default()
    var value_: T
    let pool: Pool<T>

    var creationTime: Duration
    var lastAccessed: Int64 = 0
    var poolResetCount: Int32 = 0
    var status: UInt8 = EntryStatusConstructing

    public init(pool: Pool<T>, value: T) {
        this.pool = pool
        this.value_ = value
        let now = Time.now().unixTimeStamp()
        let rnd = Random()
        rnd.setSeed(UInt64(now.milliseconds()))
        let jitter = Float64(1000) * rnd.nextFloat64()
        this.creationTime = now + Duration.millisecond(Int64(jitter))
    }

    public prop let value: T {
        get() {
            if (!(status == EntryStatusAcquired)) {
                throw Exception("entry is not acquired")
            }
            return this.value_
        }
    }

    public func acquire(): Unit {
        this.status = EntryStatusAcquired
    }

    public func release() {
        if ((status != EntryStatusAcquired)) {
            throw Exception("entry is not acquired")
        }
        this.status = EntryStatusIdle
        this.lastAccessed = Time.now().unixTimeStamp().milliseconds()
        pool.release(this)
    }

    public func idleDuration(): Duration {
        var now = Time.now().unixTimeStamp().milliseconds()
        var diff = now - this.lastAccessed
        return Duration.nanosecond(diff)
    }
}
