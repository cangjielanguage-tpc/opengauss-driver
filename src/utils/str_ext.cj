package utils

public interface StringExtention {
    func partition(c: Char): (String, Char, String)
    func rpartition(c: Char): (String, Char, String)
}

extend String <: StringExtention {
    public func partition(c: Char): (String, Char, String) {
        match (this.indexOf(c)) {
            case Some(i) =>
                return (this[0..i], c, if (i < this.size - 1) {
                        this[i + 1..this.size]
                    } else {
                        ""
                    })
            case _ => return ("", c, "")
        }
    }
    public func rpartition(c: Char): (String, Char, String) {
        match (this.lastIndexOf(c)) {
            case Some(i) =>
                return (this[0..i], c, if (i < this.size - 1) {
                        this[i + 1..this.size]
                    } else {
                        ""
                    })
            case _ => return ("", c, "")
        }
    }
}

public func formatTS(ts: String): String {
    let tsit = ts.iterator()
    let sb = StringBuilder()
    let nanosb = StringBuilder()
    var state = 0
    while (true) {
        let c = tsit.next() ?? break
        match {
            case c == '.' =>
                sb.append(c)
                state = 1
            case c >= '0' || c <= '9' =>
                if (state == 1) {
                    nanosb.append(c)
                } else {
                    sb.append(c)
                }
            case _ =>
                if (state == 1) {
                    var nano = nanosb.toString()
                    nano = nano.padRight(3, paddingChar: '0')
                    sb.append(nano)
                    state = 0
                    nanosb.clear()
                }
                sb.append(c)
        }
    }
    if (nanosb.size > 0) {
        var nano = nanosb.toString()
        nano = nano.padRight(3, paddingChar: '0')
        sb.append(nano)
    }
    return sb.toString()
}
