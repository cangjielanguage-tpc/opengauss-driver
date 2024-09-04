package pgconn

from std import collection.*
from std import time.*
from net import tls.{TlsClientConfig}

public struct Config <: ToString & Equatable<Config> {
    public var scheme = DBType.Postgres
    public var host = "127.0.0.1"
    public var port = 5432u16
    public var database = "postgres"
    public var user = "postgres"
    public var password = ""
    public var connTimeout: Option<Duration> = None
    public var tlsconfig: Option<TlsClientConfig> = None
    public var params = HashMap<String, String>()

    public operator func ==(rhs: Config): Bool {
        match ((tlsconfig, rhs.tlsconfig)) {
            case (Some(lt), Some(rt)) => match ((lt.clientCertificate, rt.clientCertificate)) {
                case (Some(lca), Some(rca)) => if (lca[0] != rca[0]) {
                    return false
                }
                // refEq(lca[1], rca[1])
                case (None, None) => ()
                case _ => return false
            }
            case (None, None) => ()
            case _ => return false
        }
        return scheme == rhs.scheme && host == rhs.host && port == rhs.port && database == rhs.database && user == rhs.
            user && password == rhs.password && connTimeout == rhs.connTimeout && params == rhs.params
    }

    public operator func !=(rhs: Config): Bool {
        return !(this == rhs)
    }

    public func toString(): String {
        return "host='${host}', port='${port}', database='${database}', user='${user}', password='${password}', params='${params}'"
    }
}
