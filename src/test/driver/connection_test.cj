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

import std.unittest.*
import std.unittest.testmacro.*
import std.database.sql.*
import std.time.*
import std.sync.*
import opengauss.utils.*
import opengauss.driver.*

@Test
public class TestConnection {
    @TestCase
    func testConcurrentSingleConnectionMultiStatement(): Unit {
        println("testConcurrentSingleConnectionMultiStatement--------------------------")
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
            let sql1fut: Future<Unit> = spawn {
                 =>
                let sql1 = "select 'sql1', pg_sleep(2), now()"
                let statement = conn.prepareStatement(sql1)
                for (i in 0..10) {
                    println("${DateTime.now()} sql1 ${i}")
                    try (qr = statement.query()) {
                        var sql = SqlVarchar("")
                        var sl = SqlVarchar("")
                        var now = SqlTimestamp(DateTime.UnixEpoch)
                        while (qr.next(sql, sl, now)) {
                            println("${DateTime.now()} ${sql.value} ${sl.value} ${now.value}")
                        }
                        sleep(Duration.second)
                    } catch (ex: Exception) {
                        println("sql1 exception: ${ex}")
                        ex.printStackTrace()
                        @Assert(false)
                    }
                }
            }

            let sql2fut: Future<Unit> = spawn {
                 =>
                let sql2 = "select 'sql2', now()"
                let statement = conn.prepareStatement(sql2)
                for (i in 0..10) {
                    println("${DateTime.now()} sql2 ${i}")
                    try (qr = statement.query()) {
                        var sql = SqlVarchar("")
                        var now = SqlTimestamp(DateTime.UnixEpoch)
                        while (qr.next(sql, now)) {
                            println("${DateTime.now()} ${sql.value} ${now.value}")
                        }
                    } catch (ex: Exception) {
                        println("sql2 exception: ${ex}")
                        ex.printStackTrace()
                        @Assert(false)
                    }
                }
            }

            sql1fut.get()
            sql2fut.get()
        } catch (ex: Exception) {
            println("testConcurrentSingleConnectionMultiStatement exception: ${ex}")
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testConcurrentMultiConnection(): Unit {
        println("testConcurrentMultiConnection--------------------------")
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
        let sql1fut: Future<Unit> = spawn {
             => try (conn = ds.connect()) {
                let sql1 = "select 'sql1', pg_sleep(2), now()"
                let statement = conn.prepareStatement(sql1)
                for (i in 0..10) {
                    println("${DateTime.now()} sql1 ${i}")
                    try (qr = statement.query()) {
                        var sql = SqlVarchar("")
                        var sl = SqlVarchar("")
                        var now = SqlTimestamp(DateTime.UnixEpoch)
                        while (qr.next(sql, sl, now)) {
                            println("${DateTime.now()} ${sql.value} ${sl.value} ${now.value}")
                        }
                    } catch (ex: Exception) {
                        println("sql1 exception: ${ex}")
                        ex.printStackTrace()
                        @Assert(false)
                    }
                }
            } catch (ex: Exception) {
                println("testConcurrentMultiConnection exception: ${ex}")
                ex.printStackTrace()
                @Assert(false)
            }
        }

        let sql2fut: Future<Unit> = spawn {
             => try (conn = ds.connect()) {
                let sql2 = "select 'sql2', now()"
                let statement = conn.prepareStatement(sql2)
                for (i in 0..10) {
                    println("${DateTime.now()} sql2 ${i}")
                    try (qr = statement.query()) {
                        var sql = SqlVarchar("")
                        var now = SqlTimestamp(DateTime.UnixEpoch)
                        while (qr.next(sql, now)) {
                            println("${DateTime.now()} ${sql.value} ${now.value}")
                        }
                    } catch (ex: Exception) {
                        println("sql2 exception: ${ex}")
                        ex.printStackTrace()
                        @Assert(false)
                    }
                }
            } catch (ex: Exception) {
                println("testConcurrentMultiConnection exception: ${ex}")
                ex.printStackTrace()
                @Assert(false)
            }
        }

        sql1fut.get()
        sql2fut.get()
    }

    @TestCase
    func testConnection(): Unit {
        println("testConnection--------------------------")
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
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into simpletest1(id, updatetime, text1) values(?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var id = SqlVarchar("testConnection ${DateTime.now()}")
            var updatetime = SqlTimestamp(DateTime.now())
            var text1 = SqlVarchar("${id.value + " text1"}")
            var updateresult = statement.update(id, updatetime, text1)
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select id, updatetime, text1 from simpletest1 where id = ?"
            statement = conn.prepareStatement(sql)
            let updatetimeGot = SqlTimestamp(DateTime.UnixEpoch)
            let text1Got = SqlVarchar("")
            let queryResult = statement.query(id)
            var count: Int32 = 0
            while (queryResult.next(id, updatetimeGot, text1Got)) {
                println("updatetimeGot=${updatetimeGot.value} updatetime=${updatetime.value}")
                println("text1Got=${text1Got.value} text1=${text1.value}")
                if (updatetimeGot.value != updatetime.value) {
                    println(
                        "updatetimeGot.nanosecond=${updatetimeGot.value.nanosecond} updatetime.nanosecond=${updatetime.value.nanosecond}"
                    )
                    println("updatetimeGot.zone=${updatetimeGot.value.zone} updatetime.zone=${updatetime.value.zone}")
                }
                @Assert(updatetimeGot.value.toString("yyyy-MM-dd HH:mm:ss.S") == updatetime.value.toString("yyyy-MM-dd HH:mm:ss.S"))
                @Assert(text1Got.value == text1.value)
                count++
            }
            @Assert(count == 1)
            statement.close()

            conn.close()
            @Assert(conn.state == ConnectionState.Closed)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testConnectionTransaction(): Unit {
        println("testConnectionTransaction--------------------------")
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
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var transaction = conn.createTransaction()
            transaction.begin()
            var sql = "insert into simpletest1(id, updatetime, text1) values(?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var id = SqlVarchar("testConnectionTransaction ${DateTime.now()}")
            var updatetime = SqlTimestamp(DateTime.now())
            var text1 = SqlVarchar("${id.value + " text1"}")
            var updateresult = statement.update(id, updatetime, text1)
            @Assert(updateresult.rowCount == 1)
            statement.close()

            // 在事务中应该可以获取到数据
            sql = "select id, updatetime, text1 from simpletest1 where id = ?"
            statement = conn.prepareStatement(sql)
            var updatetimeGot = SqlTimestamp(DateTime.UnixEpoch)
            var text1Got = SqlVarchar("")
            var queryResult = statement.query(id)
            var count: Int32 = 0
            while (queryResult.next(id, updatetimeGot, text1Got)) {
                println("updatetimeGot=${updatetimeGot.value} updatetime=${updatetime.value}")
                println("text1Got=${text1Got.value} text1=${text1.value}")
                if (updatetimeGot.value != updatetime.value) {
                    println(
                        "updatetimeGot.nanosecond=${updatetimeGot.value.nanosecond} updatetime.nanosecond=${updatetime.value.nanosecond}"
                    )
                    println("updatetimeGot.zone=${updatetimeGot.value.zone} updatetime.zone=${updatetime.value.zone}")
                }
                @Assert(updatetimeGot.value.toString("yyyy-MM-dd HH:mm:ss.S") == updatetime.value.toString("yyyy-MM-dd HH:mm:ss.S"))
                @Assert(text1Got.value == text1.value)
                count++
            }
            @Assert(count == 1)
            statement.close()

            // 事务rollback操作
            transaction.rollback()

            // 因为执行了rollback，因此应该不可以获取到数据
            sql = "select id, updatetime, text1 from simpletest1 where id = ?"
            statement = conn.prepareStatement(sql)
            updatetimeGot = SqlTimestamp(DateTime.UnixEpoch)
            text1Got = SqlVarchar("")
            queryResult = statement.query(id)
            count = 0
            while (queryResult.next(id, updatetimeGot, text1Got)) {
                @Assert(false)
                count++
            }
            @Assert(count == 0)
            statement.close()

            sleep(Duration.second)

            transaction.begin()

            sql = "insert into simpletest1(id, updatetime, text1) values(?, ?, ?)"
            statement = conn.prepareStatement(sql)
            id = SqlVarchar("testConnectionTransaction ${DateTime.now()}")
            updatetime = SqlTimestamp(DateTime.now())
            text1 = SqlVarchar("${id.value + " text1"}")
            updateresult = statement.update(id, updatetime, text1)
            @Assert(updateresult.rowCount == 1)
            statement.close()

            // 在事务中应该可以获取到数据
            sql = "select id, updatetime, text1 from simpletest1 where id = ?"
            statement = conn.prepareStatement(sql)
            updatetimeGot = SqlTimestamp(DateTime.UnixEpoch)
            text1Got = SqlVarchar("")
            queryResult = statement.query(id)
            count = 0
            while (queryResult.next(id, updatetimeGot, text1Got)) {
                println("updatetimeGot=${updatetimeGot.value} updatetime=${updatetime.value}")
                println("text1Got=${text1Got.value} text1=${text1.value}")
                if (updatetimeGot.value != updatetime.value) {
                    println(
                        "updatetimeGot.nanosecond=${updatetimeGot.value.nanosecond} updatetime.nanosecond=${updatetime.value.nanosecond}"
                    )
                    println("updatetimeGot.zone=${updatetimeGot.value.zone} updatetime.zone=${updatetime.value.zone}")
                }
                @Assert(updatetimeGot.value.toString("yyyy-MM-dd HH:mm:ss.S") == updatetime.value.toString("yyyy-MM-dd HH:mm:ss.S"))
                @Assert(text1Got.value == text1.value)
                count++
            }
            @Assert(count == 1)
            statement.close()

            // 事务commit操作
            transaction.commit()

            // 因为执行了commit，因此应该可以获取到数据
            sql = "select id, updatetime, text1 from simpletest1 where id = ?"
            statement = conn.prepareStatement(sql)
            updatetimeGot = SqlTimestamp(DateTime.UnixEpoch)
            text1Got = SqlVarchar("")
            queryResult = statement.query(id)
            count = 0
            while (queryResult.next(id, updatetimeGot, text1Got)) {
                println("updatetimeGot=${updatetimeGot.value} updatetime=${updatetime.value}")
                println("text1Got=${text1Got.value} text1=${text1.value}")
                if (updatetimeGot.value != updatetime.value) {
                    println(
                        "updatetimeGot.nanosecond=${updatetimeGot.value.nanosecond} updatetime.nanosecond=${updatetime.value.nanosecond}"
                    )
                    println("updatetimeGot.zone=${updatetimeGot.value.zone} updatetime.zone=${updatetime.value.zone}")
                }
                @Assert(updatetimeGot.value.toString("yyyy-MM-dd HH:mm:ss.S") == updatetime.value.toString("yyyy-MM-dd HH:mm:ss.S"))
                @Assert(text1Got.value == text1.value)
                count++
            }
            @Assert(count == 1)
            statement.close()

            conn.close()
            @Assert(conn.state == ConnectionState.Closed)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
