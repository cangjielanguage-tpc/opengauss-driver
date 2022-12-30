package sema

from std import sync.*
import collections.*

public class BoundedQueue<T> {
    let m: MultiConditionMonitor = MultiConditionMonitor()
    var notFull: ConditionID
    var notEmpty: ConditionID
    var maxSize: Int64
    let items: Queue<T>

    public init(maxSize: Int64) {
        this.maxSize = maxSize
        items = Queue<T>(maxSize)
        synchronized(m) {
            notFull = m.newCondition()
            notEmpty = m.newCondition()
        }
    }

    public prop let size: Int64 {
        get() {
            synchronized(m) {
                return items.size
            }
        }
    }

    public func put(x: T) {
        synchronized(m) {
            while (items.size == maxSize) {
                // If the queue is full, wait for the "queue notFull" event.
                m.wait(notFull)
            }
            items.put(x)
            m.notify(notEmpty)
        }
    }

    public func get(timeout: UInt64): Option<T> {
        synchronized(m) {
            while (items.size == 0) {
                // If the queue is empty, wait for the "queue notEmpty" event.
                var w = m.wait(notEmpty, timeout: timeout)
                if (!w) {
                    return None
                }
            }
            let x = items.get()
            m.notify(notFull)
            return x
        }
    }

    public func tryGet(): Option<T> {
        synchronized(m) {
            if (items.size == 0) {
                println("queue is empty")
                return None
            }
            let x = items.get()
            m.notify(notFull)
            return x
        }
    }
}
