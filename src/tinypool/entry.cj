package tinypool

from std import random.Random
from std import time.*

public class Entry<T> {
    let EntryStatusConstructing = 1u8
    let EntryStatusIdle = 2u8
    let EntryStatusAcquired = 3u8

    let logger = slog.Default()
    var value_: T
    let pool: Pool<T>

    var creationTime: Duration = Duration.second(0)
    var lastAccessed: Int64 = 0
    var poolResetCount: Int32 = 0
    var status: UInt8 = EntryStatusConstructing
    let objId: UInt64

    public init(pool: Pool<T>, value: T) {
        this.pool = pool
        this.value_ = value
        let rnd = Random()
        rnd.setSeed(UInt64(Time.now().unixTimeStamp().milliseconds()))
        objId = rnd.nextUInt64()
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
        logger.debug("release entry ${objId}")
        pool.release(this)
    }

    public func discard() {
        if ((status != EntryStatusAcquired)) {
            throw Exception("entry is not acquired")
        }
        pool.discard(this)
    }

    public func idleDuration(): Duration {
        var now = Time.now().unixTimeStamp().milliseconds()
        var diff = now - this.lastAccessed
        return Duration.nanosecond(diff)
    }
}
