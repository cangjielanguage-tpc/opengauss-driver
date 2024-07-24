/**
 * Copyright (c) [2022] Huawei Technologies Co., Ltd.
 * [opengauss-driver] is licensed under Mulan PSL v2.
 * You can use this software according to the terms and conditions of the Mulan PSL v2. 
 * You may obtain a copy of Mulan PSL v2 at:
 *            http://license.coscl.org.cn/MulanPSL2 
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, 
 * WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, 
 * INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.  
 * See the Mulan PSL v2 for more details. 
 */

package opengauss

internal import std.collection.*
internal import std.format.*
internal import std.sync.*
internal import std.time.*
internal import std.log.*
internal import std.socket.*
internal import std.database.sql.*
internal import encoding.json.*
internal import net.tls.*
import opengauss.driver.*
import opengauss.pgconn.*
import opengauss.sema.*
import opengauss.collections.*
import opengauss.url.*
import opengauss.sqlpool.*
import opengauss.slog

let logger = slog.Default()

func do_insert(cn: Connection): Unit {
    let sql = "INSERT INTO some_types (created_at,updated_at,deleted_at,source) VALUES (?,?,NULL,?) RETURNING id"
    try (st = cn.prepareStatement(sql)) {
        let create_at = SqlTimestamp(DateTime.now())
        let updated_at = SqlTimestamp(DateTime.now())
        let source = SqlVarchar("walawala")
        let ur = st.update(create_at, updated_at, source)
        logger.info("${ur.rowCount}, ${ur.lastInsertId}")
    } catch (e: Exception) {
        logger.error(e.message)
        e.printStackTrace()
    }
}

func do_query_single(cn: Connection): Unit {
    let sql = "SELECT * FROM public.change_logs ORDER BY id ASC"
    try (st = cn.prepareStatement(sql)) {
        let qr = st.query()
        let id = SqlVarchar("")
        let create_at = SqlTimestamp(DateTime.UnixEpoch)
        let object_id = SqlVarchar("")
        let object_type = SqlVarchar("")
        let raw_object = SqlVarchar("")
        let raw_meta = SqlVarchar("")
        let raw_diff = SqlVarchar("")
        while (qr.next(id, create_at, object_id, object_type, raw_object, raw_meta, raw_diff)) {
            logger.info(
                "${id.value} ${create_at.value} ${object_id.value} ${object_type.value} ${raw_object.value} ${raw_meta.value} ${raw_diff.value}"
            )
        }
        qr.close()
    } catch (e: Exception) {
        logger.error("main exception ${e.message}")
        e.printStackTrace()
    }
}
func do_query1(i: Int64, db: Datasource) {
    logger.info("do_query1 ${i}")
    try {
        let cn = db.connect()
        let sql = "SELECT * FROM public.some_types WHERE id = $1 ORDER BY id ASC"
        try (st = cn.prepareStatement(sql)) {
            let id = SqlBigInt(i % 8)
            let qr = st.query(id)
            let create_at = SqlTimestamp(DateTime.UnixEpoch)
            let updated_at = SqlTimestamp(DateTime.UnixEpoch)
            let deleted_at = SqlTimestamp(DateTime.UnixEpoch)
            let source = SqlVarchar("")
            while (qr.next(id, create_at, updated_at, deleted_at, source)) {
                logger.info(
                    "${id.value} ${create_at.value} ${updated_at.value} ${deleted_at.value} ${source.value} "
                )
            }
            qr.close()
        }
        cn.close()
    } catch (e: Exception) {
        logger.error("main exception ${e.message}")
        e.printStackTrace()
    } finally {}
    sleep(Duration.second * 5)
}

func test_parallel_query(db: Datasource): Unit {
    let list = ArrayList<Future<Unit>>()
    for (i in 0..40) {
        let fut = spawn {
             => do_query1(i, db)
        }
        list.append(fut)
    }
    for (fut in list) {
        fut.get()
    }
    db.close()
}
func multi_query(db: Datasource) {
    for (i in 0..40) {
        do_query1(i, db)
    }
}
func test_og(): Unit {
    var url = "opengauss://gorm:pass@127.0.0.1:5432/loggable?sslmode=disable"
    let drv = DriverManager.getDriver("postgres") ?? return
    let ds = drv.open(url)
    println("connect opengauss OK.")
}
func test_pg(): Unit {
    logger.level = LogLevel.DEBUG
    var tlsconfig = TlsClientConfig()

    // tlsconfig.privateKeyFile = "client.key"
    // tlsconfig.certificateChainFile = "client.crt"
    registerTLSConfig("custom", tlsconfig)

    var url = "postgres://gorm:pass@127.0.0.1:5432/loggable?sslmode=disable"
    let drv = DriverManager.getDriver("postgres") ?? return
    let ds = drv.open(url)
    try (cn = ds.connect()) {
        do_query_single(cn)
    }
    println("ping postgres OK.")
    // do_query1(2, ds)
    // do_insert(ds)
    // do_query1(3, ds)
    // multi_query(ds)
    // test_parallel_query(ds)
}
