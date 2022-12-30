package url

from std import collection.*
from std import convert.*
import utils.*

// scheme:[//authority]path;params[?query][#fragment]
public class URL <: ToString {
    public var scheme = ""
    public var authority = Authority("")
    public var path = ""
    public var params = HashMap<String, String>()
    public var rawQuery = ""
    public var fragment = ""

    func parseQuery() {
        var nvs = rawQuery.split('&')
        for (nv in nvs) {
            let (n, _, v) = nv.partition('=')
            if (n.size > 0) {
                params.put(n, v)
            }
        }
    }

    public func toString(): String {
        return 
            "scheme='${scheme}', authority='${authority}', path='${path}', rawQuery='${rawQuery}', params=${params}, fragment='${fragment}'"
    }
}

// user:password@host:port,host2:port2
public struct Authority <: ToString {
    public var userinfo = UserInfo("")
    public var hostinfo: String
    public var hostname = ""
    public var port = ""
    public init(authority: String) {
        // split userinfo
        let (ui, _, hi) = authority.rpartition('@')
        if (ui.size > 0) {
            userinfo = UserInfo(ui)
            hostinfo = hi
        } else {
            hostinfo = authority
        }

        // split host & port info
        // check if ipv6 addr
        let (_, _, hps) = hostinfo.partition('[')
        if (hps.size > 0) {
            // check right ]
            var (h, _, pi) = hps.partition(']')
            if (h.size == 0) {
                throw Exception("invalid ipv6 host ${hostinfo}")
            }
            hostname = h
            let (_, _, p) = pi.partition(':')
            port = p
        } else {
            // not ipv6
            let (h, _, p) = hostinfo.partition(':')
            hostname = h
            port = p
        }
    }
    public func portNumber(): UInt16 {
        if (this.port.size > 0) {
            try {
                return UInt16.parse(this.port)
            } catch (e: Exception) {
                return 0
            }
        }
        return 0
    }
    public func toString(): String {
        return "userinfo='${userinfo}', hostinfo='${hostinfo}', hostname='${hostname}', port='${port}'"
    }
}

public struct UserInfo <: ToString {
    public var username = ""
    public var password = ""
    public init(userinfo: String) {
        var up = userinfo.partition(':')
        username = up[0]
        password = up[2]
    }
    public func toString(): String {
        return "username='${username}', password='${password}'"
    }
}
