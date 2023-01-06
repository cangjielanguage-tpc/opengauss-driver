package pgconn

from std import collection.*
from std import time.*
from net import tls.*

public struct Config <: ToString {
    public var scheme = DBType.Postgres
    public var host = "127.0.0.1"
    public var port = 5432u16
    public var database = "postgres"
    public var user = "postgres"
    public var password = ""
    public var connTimeout: Option<Duration> = None
    public var tlsconfig: Option<TlsClientConfig> = None
    public var params = HashMap<String, String>()
    public func toString(): String {
        return 
            "host='${host}', port='${port}', database='${database}', user='${user}', password='${password}', params='${params}'"
    }
}
