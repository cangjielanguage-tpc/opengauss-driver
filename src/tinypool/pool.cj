package tinypool

from std import sync.*
from std import time.*
from std import collection.*
import sema.*

public interface Pool<T> {
    func acquire(timeout: UInt64): Option<Entry<T>>

    func release(entry: Entry<T>): Option<Unit>

    func discard(entry: Entry<T>): Option<Unit>

    func stat(): Stat
}
