package driver

from std import log.*
from std import socket.*
from std import sql.*
from net import tls.*
import pgconn.*
import proto3.*
import sqlpool.*
import slog.*

let logger = slog.Default()

let pg = {
     => register("postgres", PgDriver)
}()

public func PgDriver(): Driver {
    return PGDriver()
}

public class PGDriver <: Driver {
    public init() {}
    public func openDb(connstr: String): Database {
        logger.debug("in PGDriver.openDb ${connstr}")
        let urlparse = URLParser(connstr)
        if (let Some(cfg) = urlparse.parse()) {
            logger.debug("${cfg}")
            return PGDB(cfg)
        }
        throw SqlException("failed to parse as URL ${connstr}")
    }
}
