from std import collection.*
from std import format.*
from std import sync.*
from std import time.*
from std import log.*
from std import socket.*
from std import sql.*
from encoding import json.*
from net import tls.*
import driver.*
import pgconn.*
import sema.*
import collections.*
import url.*
import sqlpool.*
import slog.*

let logger = slog.Default()

func do_insert(db: Database): Unit {
    let cn = db.connect()
    let sql = 
        #"INSERT INTO "some_types" ("created_at","updated_at","deleted_at","source") VALUES ('2022-12-29 11:02:25.566','2022-12-29 11:02:25.566',NULL,'Dec 15 11:02:25') RETURNING "id""#
    try (st = cn.prepareStmt(sql)) {
        if (let Update(ur) = st.execute()) {
            logger.debug("${ur.rowCount}, ${ur.lastInsertId}")
        }
    } catch (e: Exception) {
        logger.error(e.message)
        e.printStackTrace()
    }
}

func do_query_single(db: Database): Unit {
    let cn = db.connect()
    let sql = "SELECT * FROM public.change_logs ORDER BY id ASC"
    try (st = cn.prepareStmt(sql)) {
        if (let Query(qr) = st.execute()) {
            while (qr.next()) {
                logger.debug(
                    "${qr.getString(0)} ${qr.getTime(1)} ${qr.getString(2)} ${qr.getString(3)} ${qr.getString(6)}")
            }
            qr.close()
        }
    } catch (e: Exception) {
        logger.debug("main exception ${e.message}")
        e.printStackTrace()
    }
}

func do_query1(i: Int64, db: Database) {
    logger.debug("do_query1 ${i}")
    try {
        let cn = db.connect()
        let sql = "SELECT * FROM public.some_types WHERE id = $1 ORDER BY id ASC"
        try (st = cn.prepareStmt(sql)) {
            st.setInt64(0, i % 8)
            if (let Query(qr) = st.execute()) {
                while (qr.next()) {
                    logger.debug(
                        "${qr.getInt8(0)} ${qr.getTime(1)} ${qr.getTime(2)} ${qr.getTime(3)} ${qr.getString(4)}")
                }
                qr.close()
            }
        }
        cn.close()
    } catch (e: Exception) {
        logger.debug("main exception ${e.message}")
        e.printStackTrace()
    } finally {}
    sleep(Duration.second(5).nanoseconds())
}

func test_parallel_query(db: Database): Unit {
    let p = db.ping()

    let list = ArrayList<Future<Unit>>()
    for (i in 0..40) {
        let fut = spawn {
             => do_query1(i, db)
        }
        list.append(fut)
    }
    for (fut in list) {
        fut.getResult()
    }
    db.close()
}
func multi_query(db: Database) {
    for (i in 0..40) {
        do_query1(i, db)
    }
}
func test_og() {
    var url = "opengauss://gorm:pass@7.212.133.32:5432/loggable?sslmode=disable"
    let db = sqlpool.openDb("opengauss", url)
    let p = db.ping()
    println("ping opengauss OK.")
}
main(): Unit {
    logger.level = LogLevel.DEBUG
    var tlsconfig = TlsClientConfig("root.crt")

    // tlsconfig.privateKeyFile = "client.key"
    // tlsconfig.certificateChainFile = "client.crt"
    driver.registerTLSConfig("custom", tlsconfig)

    var url = "postgres://gorm:pass@127.0.0.1:5432/loggable?sslmode=disable"
    let db = sqlpool.openDb("postgres", url)
    let p = db.ping()
    println("ping postgres OK.")
    // do_query1(2, db)
    // do_insert(db)
    // do_query1(3, db)
    // multi_query(db)
    // test_parallel_query(db)
    // let m = MultiConditionMonitor()
    // synchronized(m) {
    //     let sig = m.newCondition()
    //     m.wait(sig)
    // }
}
