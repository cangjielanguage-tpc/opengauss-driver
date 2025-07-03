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
package opengauss.driver

internal import std.collection.*
internal import stdx.log.*
internal import std.database.sql.*
internal import std.unittest.*
import std.unittest.testmacro.*
import opengauss.sqlpool.*
import opengauss.slog

@Test
public class TestDriver {
    let logger = slog.Default()
    func query(i: Int64, db: Datasource) {
        try (conn = db.connect()) {
            let sql = "select url from shortened_urls where id=$1"
            let stmt = conn.prepareStatement(sql)
            let id = i

            stmt.set<Int64>(1, id)
            try (q = stmt.query()) {
                var url = ""
                while (q.next()) {
                    url = q.get<String>(1)

                    println("${url}")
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
            list.add(fut)
        }
        for (fut in list) {
            fut.get()
        }
        db.close()
    }
}
