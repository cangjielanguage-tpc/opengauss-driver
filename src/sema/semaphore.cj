package sema

from std import log.*
from std import random.*
from std import sync.*
from std import time.*
import slog.*

public class Semaphore <: Equatable<Semaphore> {
    let logger = slog.Default()

    let m: MultiConditionMonitor = MultiConditionMonitor()
    var semacond: ConditionID
    let maxSize: Int64
    var state: Int64
    let objId: UInt64

    public init(maxSize: Int64) {
        this.maxSize = maxSize
        state = maxSize
        let rnd = Random()
        rnd.setSeed(UInt64(Time.now().unixTimeStamp().milliseconds()))
        objId = rnd.nextUInt64()
        synchronized(m) {
            semacond = m.newCondition()
        }
    }

    public operator func !=(rhs: Semaphore): Bool {
        return this.objId != rhs.objId
    }

    public operator func ==(rhs: Semaphore): Bool {
        return this.objId == rhs.objId
    }

    public func acquire(n: Int64, timeout: UInt64): Option<Int64> {
        logger.debug("enter Semaphore acquire")
        synchronized(m) {
            var cur = state
            while (cur == 0 || cur < n) {
                var w = m.wait(semacond, timeout: timeout)
                if (!w) {
                    return None
                }
            }
            state -= n
            if (state > 0) {
                m.notify(semacond)
            }
            return n
        }
    }

    public func tryAcquire(n: Int64): Bool {
        logger.debug("enter Semaphore tryAcquire")
        synchronized(m) {
            var cur = state
            if (n <= maxSize - cur) {
                state -= n
                return true
            }
            return false
        }
    }

    public func release(n: Int64): Bool {
        logger.debug("enter Semaphore release")
        synchronized(m) {
            var cur = state
            if (cur == maxSize || cur > maxSize - n) {
                return false
            }
            state += n
            m.notify(semacond)
            return true
        }
    }
}
