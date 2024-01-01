package driver

from std import collection.*
from std import log.*
from std import database.sql.*
from std import unittest.*
from std import unittest.testmacro.*
import sqlpool.*
import slog.*

@Test
public class TestDriver {
    let logger = slog.Default()
    func query(i: Int64, db: Datasource) {
        try (conn = db.connect()) {
            let sql = "select url from shortened_urls where id=$1"
            let stmt = conn.prepareStatement(sql)
            let id = SqlBigInt(i)
            try (q = stmt.query(id)) {
                let url = SqlChar("")
                while (q.next(url)) {
                    println("${url.value}")
                }
            }
        }
        sleep(Duration.microsecond * 1000)
    }

    @TestCase
    func testquery(): Unit {
        var url = "postgres://gorm:pass@localhost:5432/loggable?sslmode=disable"
        let drv = DriverManager.getDriver("postgres") ?? return
        let db = drv.open(url)
        let p = db
        let list = ArrayList<Future<Unit>>()
        for (i in 0..40) {
            let fut = spawn {
                 => query(i, db)
            }
            list.append(fut)
        }
        for (fut in list) {
            fut.get()
        }
        db.close()
    }
}
