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
package test.driver

from std import unittest.*
from std import unittest.testmacro.*
from std import database.sql.*
import utils.*
import driver.*

@Test
public class TestRows {
    @TestCase
    func testRows(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            var sql = "insert into simpletest1(id, updatetime, text1) values(?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var id = SqlVarchar("testConnection ${DateTime.now()}")
            var updatetime = SqlTimestamp(DateTime.now())
            var text1 = SqlVarchar("${id.value + " text1"}")
            var updateresult = statement.update(id, updatetime, text1)
            statement.close()

            sql = "select id, updatetime, text1 from simpletest1 where id = ?"
            statement = conn.prepareStatement(sql)
            let updatetimeGot = SqlTimestamp(DateTime.UnixEpoch)
            let text1Got = SqlVarchar("")
            let queryResult = statement.query(id)
            var count: Int32 = 0
            let rowsOption = queryResult as Rows
            match (rowsOption) {
                case Some(rows) =>
                    println("name, typeName, displaySize, length, scale, nullable")
                    for (columnInfo in rows.columnInfos) {
                        if (columnInfo.name == "id") {
                            @Assert(columnInfo.typeName == "SqlVarchar")
                            @Assert(columnInfo.scale == 0)
                            @Assert(columnInfo.nullable == true)
                        } else if (columnInfo.name == "updatetime") {
                            @Assert(columnInfo.typeName == "SqlTimestamp")
                            @Assert(columnInfo.length == 8)
                            @Assert(columnInfo.scale == 0)
                            @Assert(columnInfo.nullable == true)
                        } else if (columnInfo.name == "text1") {
                            @Assert(columnInfo.typeName == "SqlVarchar")
                            @Assert(columnInfo.scale == 0)
                            @Assert(columnInfo.nullable == true)
                        }
                    }
                    while (rows.next(id, updatetimeGot, text1Got)) {
                        @Assert(updatetimeGot.value.toString() == updatetime.value.toString())
                        @Assert(text1Got.value == text1.value)
                        count++
                    }
                    @Assert(rows.isClosed())
                case _ => @Assert(false)
            }
            @Assert(count == 1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
