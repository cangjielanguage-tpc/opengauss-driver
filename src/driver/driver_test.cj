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
        try {
            let conn = db.connect()
            let sql = "select url from shortened_urls where id=$1"
            let stmt = conn.prepareStmt(sql)
            stmt.setInt64(0, i)
            let execResult = stmt.execute()
            var qr: QueryResult
            var ur: UpdateResult
            match (execResult) {
                case Update(u) => ur = u
                case Query(q) =>
                    {
                         => while (q.next()) {
                            println(q.columnCount)
                            for (i in 0..q.columnCount) {
                                println(q.getInt64(i))
                            }
                        }
                    }()
                case Other => println("")
            }
            conn.close()
        } catch (e: Exception) {
            logger.debug("main exception ${e.message}")
        }
        sleep(Duration.microsecond(1000).nanoseconds())
    }

    @TestCase
    func testquery(): Unit {
        var url = "postgres://gorm:pass@localhost:5432/loggable?sslmode=disable"
        let db = sqlpool.openDb("postgres", url)
        let p = db.ping()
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
