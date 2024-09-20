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

from std import database.sql.*
from std import unittest.*
from std import unittest.testmacro.*
import utils.*
import driver.*

@Test
public class TestDriver {
    @TestCase
    func testDriver(): Unit {
        try {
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
            @Assert(drv.name == "opengauss")
            @Assert(drv.version != "")
            @Assert(drv.preferredPooling == true)
            let ds = drv.open(url, ("client_encoding", "GBK"), ("TimeZone", "UTC"))
            let conn = ds.connect()
            let metaData = conn.getMetaData();
            @Assert(metaData.get("client_encoding") == "GBK")
            @Assert(metaData.get("TimeZone") == "UTC")
        } catch (ex: Exception) {
            println("testDriver exception: ${ex}")
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
