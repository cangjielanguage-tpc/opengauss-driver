package driver

from std import collection.*
from std import log.*
from std import socket.*
from std import sql.*
from std import sync.*
from net import tls.*
import pgconn.*
import proto3.*
import sqlpool.*
import slog.*

let logger = slog.Default()
let tlsConfigMux = ReentrantMutex()
let tlsConfigRegistry = HashMap<String, TlsClientConfig>()
let reservedKey = HashSet<String>(
    [
        "disable",
        "allow",
        "prefer",
        "require",
        "verify-ca",
        "verify-full"
    ]
)
let pg = {
     =>
    register("postgres", PgDriver)
    register("opengauss", OgDriver)
}()

func PgDriver(): Driver {
    return PGDriver("postgres")
}
func OgDriver(): Driver {
    return PGDriver("opengauss")
}
public func registerTLSConfig(key: String, config: TlsClientConfig) {
    let lowerKey = key.toAsciiLower()
    let (value, valid) = readBool(lowerKey)
    if (valid || reservedKey.contains(lowerKey)) {
        throw SqlException("key '${key}' is reserved")
    }
    synchronized(tlsConfigMux) {
        tlsConfigRegistry[key] = config
    }
}
public func deregisterTLSConfig(key: String) {
    synchronized(tlsConfigMux) {
        tlsConfigRegistry.remove(key)
    }
}
func getTlsConfigClone(key: String) {
    synchronized(tlsConfigMux) {
        return tlsConfigRegistry.get(key)
    }
}
func readBool(input: String) {
    match (input) {
        case "1" | "TRUE" => return (true, true)
        case "0" | "FALSE" => return (false, true)
        case _ => return (false, false)
    }
}

public class PGDriver <: Driver {
    var scheme = "postgres"
    public init() {}
    public init(scheme: String) {
        this.scheme = scheme.toAsciiLower()
    }
    public func openDb(connstr: String): Database {
        logger.debug("in PGDriver.openDb ${connstr}")
        let urlparse = URLParser(connstr)
        if (let Some(cfg) = urlparse.parse()) {
            logger.debug("${cfg}")
            var config = cfg
            if (this.scheme == "postgres") {
                config.scheme = DBType.Postgres
            } else {
                config.scheme = DBType.OpenGauss
            }
            
            let sslmode = cfg.params.get("sslmode") ?? "prefer"
            if (let Some(t) = getTlsConfigClone(sslmode)) {
                config.tlsconfig = t
            }
            return PGDB(config)
        }
        throw SqlException("failed to parse as URL ${connstr}")
    }
}
