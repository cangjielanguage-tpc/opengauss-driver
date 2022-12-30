package pgconn

from std import convert.*

public enum Command {
    | INSERT
    | DELETE
    | UPDATE
    | SELECT
    | MOVE
    | FETCH
    | COPY
}

public class CommandTag <: ToString {
    let s: String
    var cmd = ""
    var rows = 0
    var oid = 0
    public init(s: String) {
        this.s = s
        this.parse()
    }
    func parse() {
        let sa = this.s.split(" ")
        if (sa.size == 2) {
            cmd = sa[0]
            rows = Int64.parse(sa[1])
        }
        if (sa.size == 3) {
            cmd = sa[0]
            rows = Int64.parse(sa[2])
        }
    }
    public func rowsAffected(): Int64 {
        return rows
    }
    public func command(): String {
        return cmd
    }
    public func toString(): String {
        return s
    }
}
