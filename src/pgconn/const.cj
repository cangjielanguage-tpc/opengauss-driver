package pgconn

let microsecFromUnixEpochToY2K = 946684800 * 1000000
let negativeInfinityMicrosecondOffset = -9223372036854775808
let infinityMicrosecondOffset = 9223372036854775807

let datetimeFormats = [
    "yyyy-MM-dd",
    "HH:mm:ss",
    "HH:mm:ss.SS",
    "yyyy-MM-dd HH:mm:ss",
    "yyyy-MM-dd HH:mm:ss.SS",
    "yyyy-MM-dd HH:mm:ss.SSZ",
    "yyyy-MM-dd HH:mm:ssZZZZ",
    "yyyy-MM-dd HH:mm:ssSSZZZZ"
]

let pgTimestampFormats = [
    "yyyy-MM-dd HH:mm:ss.SSS",
    "yyyy-MM-dd HH:mm:ss.SS",
    "yyyy-MM-dd HH:mm:ss.S",
    "yyyy-MM-dd HH:mm:ss"
]

let pgTimestamptzFormats = [
    "yyyy-MM-dd HH:mm:ss.SSSOOOO",
    "yyyy-MM-dd HH:mm:ss.SSSO",
    "yyyy-MM-dd HH:mm:ss.SSOOOO",
    "yyyy-MM-dd HH:mm:ss.SSO"
]
