package utils

public func startWith(s: Array<Byte>, prefix: Array<Byte>): Bool {
    return (s.size >= prefix.size) && (s[0..prefix.size] == prefix)
}
