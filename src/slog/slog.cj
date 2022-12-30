package slog

from std import log.*
from std import sync.*

let logger = Box<Logger>(SimpleLogger())
var defaultLogger = AtomicReference<Box<Logger>>(logger)
public func Default(): Logger {
    return defaultLogger.load().value
}
public func setDefault(l: Logger) {
    let box = Box<Logger>(l)
    defaultLogger.store(box)
}
