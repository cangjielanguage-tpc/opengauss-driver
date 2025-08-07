/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package opengauss.test.driver

import std.database.sql.*
import std.unittest.*
import std.unittest.testmacro.*
import opengauss.utils.*
import opengauss.driver.*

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

    @TestCase
    func testPostgresDriver(): Unit {
        try {
            loadDefaultEnv()
            let drvopt = DriverManager.getDriver("postgres")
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
        } catch (ex: Exception) {
            println("testPostgresDriver exception: ${ex}")
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testChinamobiledbDriver(): Unit {
        try {
            loadDefaultEnv()
            let drvopt = DriverManager.getDriver("chinamobiledb")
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
        } catch (ex: Exception) {
            println("testPostgresDriver exception: ${ex}")
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
