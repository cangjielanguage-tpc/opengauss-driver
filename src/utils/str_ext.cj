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
    let tss = ts.split('+')
    let nss = tss[0].split('.')
    let ns = nss[1].padRight(6, paddingChar: '0')
    return "${nss[0]}.${ns}+${tss[1]}"
}
