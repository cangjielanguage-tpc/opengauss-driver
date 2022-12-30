package sqlpool

from std import collection.*
from std import sync.*

let regMut = ReentrantMutex()
var drivers = HashMap<String, Driver>()

public func register(driverName: String, drv: () -> Driver) {
    synchronized(regMut) {
        if (drivers.contains(driverName)) {
            throw SqlException("${driverName} registed dumplicated")
        }
        drivers.put(driverName, drv())
    }
}

public func openDb(driverName: String, url: String): Database {
    let drv: Option<Driver>
    synchronized(regMut) {
        drv = drivers.get(driverName)
    }
    match (drv) {
        case Some(v) =>
            {
                 =>
                var pool = PooledDatabase(v.openDb(url))
                return pool
            }()
        case _ => throw SqlException("${driverName} not registed")
    }
}
