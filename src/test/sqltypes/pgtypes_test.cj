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

package opengauss.test.sqltypes

import std.unittest.*
import std.unittest.testmacro.*
import std.database.sql.*
import std.io.*
import std.time.*
import std.time
import std.format.*
import std.convert.*
import opengauss.driver.*
import opengauss.utils.{bytesToString, BytesExtension, getEnvString, loadDefaultEnv}

@Test
public class TestTypes {
    @TestCase
    func testSqlChar(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlChar("c1")
            var varchar1 = SqlChar("c2")
            var clob1 = SqlChar("c3")
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("cgc4".toArray())
            var boolean1 = SqlChar("true")
            var tinyint1 = SqlChar("5")
            var smallint1 = SqlChar("6")
            var integer1 = SqlChar("7")
            var bigint1 = SqlChar("8")
            var real1 = SqlChar("9")
            var double1 = SqlChar("10")
            var date1 = SqlChar("2020-01-01")
            var time1 = SqlChar("20:01:01")
            var timetz1 = SqlChar("20:01:02+08")
            var timestamp1 = SqlChar("2020-01-05 01:10:11")
            var interval1 = SqlChar("1000")
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlChar("")
            var varchar1Got = SqlChar("")
            var clob1Got = SqlChar("")
            var blob1Got = SqlChar("")
            var boolean1Got = SqlChar("")
            var tinyint1Got = SqlChar("")
            var smallint1Got = SqlChar("")
            var integer1Got = SqlChar("")
            var bigint1Got = SqlChar("")
            var real1Got = SqlChar("")
            var double1Got = SqlChar("")
            var date1Got = SqlChar("")
            var time1Got = SqlChar("")
            var timetz1Got = SqlChar("")
            var timestamp1Got = SqlChar("")
            var interval1Got = SqlChar("")
            let queryResult = statement.query(varchar1)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                @Assert(clob1Got.value.toString() == clob1.value.toString())
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                @Assert(real1Got.value.toString() == real1.value.toString())
                @Assert(double1Got.value.toString() == double1.value.toString())
                var date1GotTime = DateTime.parse(date1Got.value, "yyyy-MM-dd HH:mm:ss")
                var date1Time = DateTime.parse(date1.value + " 00:00:00", "yyyy-MM-dd HH:mm:ss")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                var time1GotTime = DateTime.parse("1970-01-01 " + time1Got.value, "yyyy-MM-dd HH:mm:ss")
                var time1Time = DateTime.parse("1970-01-01 " + time1.value, "yyyy-MM-dd HH:mm:ss")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                var timetz1GotTime = DateTime.parse("1970-01-01 " + timetz1Got.value, "yyyy-MM-dd HH:mm:ssO")
                var timetz1Time = DateTime.parse("1970-01-01 " + timetz1.value, "yyyy-MM-dd HH:mm:ssO")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                @Assert(interval1Got.value.toString() == interval1.value.toString() + " days")
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlNullableChar(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlNullableChar("nullablec1")
            var varchar1 = SqlNullableChar("nullablec2")
            var clob1 = SqlNullableChar("nullablec3")
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("nullablecgc4".toArray())
            var boolean1 = SqlNullableChar("true")
            var tinyint1 = SqlNullableChar("5")
            var smallint1 = SqlNullableChar("6")
            var integer1 = SqlNullableChar("7")
            var bigint1 = SqlNullableChar("8")
            var real1 = SqlNullableChar("9")
            var double1 = SqlNullableChar("10")
            var date1 = SqlNullableChar("2020-01-01")
            var time1 = SqlNullableChar("20:01:01")
            var timetz1 = SqlNullableChar("20:01:02+08")
            var timestamp1 = SqlNullableChar("2020-01-05 01:10:11")
            var interval1 = SqlNullableChar("1000")
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlNullableChar("")
            var varchar1Got = SqlNullableChar("")
            var clob1Got = SqlNullableChar("")
            var blob1Got = SqlNullableChar("")
            var boolean1Got = SqlNullableChar("")
            var tinyint1Got = SqlNullableChar("")
            var smallint1Got = SqlNullableChar("")
            var integer1Got = SqlNullableChar("")
            var bigint1Got = SqlNullableChar("")
            var real1Got = SqlNullableChar("")
            var double1Got = SqlNullableChar("")
            var date1Got = SqlNullableChar("")
            var time1Got = SqlNullableChar("")
            var timetz1Got = SqlNullableChar("")
            var timestamp1Got = SqlNullableChar("")
            var interval1Got = SqlNullableChar("")
            let queryResult = statement.query(varchar1)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                @Assert(getString(char1Got.value).trimAscii() == getString(char1.value).trimAscii())
                @Assert(getString(varchar1Got.value) == getString(varchar1.value))
                @Assert(getString(clob1Got.value) == getString(clob1.value))
                @Assert(getString(blob1Got.value) == bytesToString(blob1.value))
                @Assert(getString(boolean1Got.value)[0] == getString(boolean1.value)[0])
                @Assert(getString(tinyint1Got.value) == getString(tinyint1.value))
                @Assert(getString(smallint1Got.value) == getString(smallint1.value))
                @Assert(getString(integer1Got.value) == getString(integer1.value))
                @Assert(getString(bigint1Got.value) == getString(bigint1.value))
                @Assert(getString(real1Got.value) == getString(real1.value))
                @Assert(getString(double1Got.value) == getString(double1.value))
                var date1GotTime = DateTime.parse(getString(date1Got.value), "yyyy-MM-dd HH:mm:ss")
                var date1Time = DateTime.parse(getString(date1.value) + " 00:00:00", "yyyy-MM-dd HH:mm:ss")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                var time1GotTime = DateTime.parse("1970-01-01 " + getString(time1Got.value), "yyyy-MM-dd HH:mm:ss")
                var time1Time = DateTime.parse("1970-01-01 " + getString(time1.value), "yyyy-MM-dd HH:mm:ss")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                var timetz1GotTime = DateTime.parse("1970-01-01 " + getString(timetz1Got.value), "yyyy-MM-dd HH:mm:ssO")
                var timetz1Time = DateTime.parse("1970-01-01 " + getString(timetz1.value), "yyyy-MM-dd HH:mm:ssO")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                @Assert(getString(timestamp1Got.value) == getString(timestamp1.value))
                @Assert(getString(interval1Got.value) == getString(interval1.value) + " days")
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlVarchar(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlVarchar("vc1")
            var varchar1 = SqlVarchar("vc2")
            var clob1 = SqlVarchar("vc3")
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("vcgc4".toArray())
            var boolean1 = SqlVarchar("false")
            var tinyint1 = SqlVarchar("15")
            var smallint1 = SqlVarchar("16")
            var integer1 = SqlVarchar("17")
            var bigint1 = SqlVarchar("18")
            var real1 = SqlVarchar("19")
            var double1 = SqlVarchar("20")
            var date1 = SqlVarchar("2021-01-01")
            var time1 = SqlVarchar("21:01:01")
            var timetz1 = SqlVarchar("21:01:02+08")
            var timestamp1 = SqlVarchar("2021-01-05 01:10:11")
            var interval1 = SqlVarchar("2000")
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlVarchar("")
            var varchar1Got = SqlVarchar("")
            var clob1Got = SqlVarchar("")
            var blob1Got = SqlVarchar("")
            var boolean1Got = SqlVarchar("")
            var tinyint1Got = SqlVarchar("")
            var smallint1Got = SqlVarchar("")
            var integer1Got = SqlVarchar("")
            var bigint1Got = SqlVarchar("")
            var real1Got = SqlVarchar("")
            var double1Got = SqlVarchar("")
            var date1Got = SqlVarchar("")
            var time1Got = SqlVarchar("")
            var timetz1Got = SqlVarchar("")
            var timestamp1Got = SqlVarchar("")
            var interval1Got = SqlVarchar("")
            let queryResult = statement.query(varchar1)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                @Assert(clob1Got.value.toString() == clob1.value.toString())
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                @Assert(real1Got.value.toString() == real1.value.toString())
                @Assert(double1Got.value.toString() == double1.value.toString())
                var date1GotTime = DateTime.parse(date1Got.value, "yyyy-MM-dd HH:mm:ss")
                var date1Time = DateTime.parse(date1.value + " 00:00:00", "yyyy-MM-dd HH:mm:ss")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                var time1GotTime = DateTime.parse("1970-01-01 " + time1Got.value, "yyyy-MM-dd HH:mm:ss")
                var time1Time = DateTime.parse("1970-01-01 " + time1.value, "yyyy-MM-dd HH:mm:ss")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                var timetz1GotTime = DateTime.parse("1970-01-01 " + timetz1Got.value, "yyyy-MM-dd HH:mm:ssO")
                var timetz1Time = DateTime.parse("1970-01-01 " + timetz1.value, "yyyy-MM-dd HH:mm:ssO")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                @Assert(interval1Got.value.toString() == interval1.value.toString() + " days")
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlNullableVarchar(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlNullableVarchar("nullablevc1")
            var varchar1 = SqlNullableVarchar("nullablevc2")
            var clob1 = SqlNullableVarchar("nullablevc3")
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("nullablevcgc4".toArray())
            var boolean1 = SqlNullableVarchar("false")
            var tinyint1 = SqlNullableVarchar("15")
            var smallint1 = SqlNullableVarchar("16")
            var integer1 = SqlNullableVarchar("17")
            var bigint1 = SqlNullableVarchar("18")
            var real1 = SqlNullableVarchar("19")
            var double1 = SqlNullableVarchar("20")
            var date1 = SqlNullableVarchar("2021-01-01")
            var time1 = SqlNullableVarchar("21:01:01")
            var timetz1 = SqlNullableVarchar("21:01:02+08")
            var timestamp1 = SqlNullableVarchar("2021-01-05 01:10:11")
            var interval1 = SqlNullableVarchar("2000")
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlNullableVarchar("")
            var varchar1Got = SqlNullableVarchar("")
            var clob1Got = SqlNullableVarchar("")
            var blob1Got = SqlNullableVarchar("")
            var boolean1Got = SqlNullableVarchar("")
            var tinyint1Got = SqlNullableVarchar("")
            var smallint1Got = SqlNullableVarchar("")
            var integer1Got = SqlNullableVarchar("")
            var bigint1Got = SqlNullableVarchar("")
            var real1Got = SqlNullableVarchar("")
            var double1Got = SqlNullableVarchar("")
            var date1Got = SqlNullableVarchar("")
            var time1Got = SqlNullableVarchar("")
            var timetz1Got = SqlNullableVarchar("")
            var timestamp1Got = SqlNullableVarchar("")
            var interval1Got = SqlNullableVarchar("")
            let queryResult = statement.query(varchar1)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                @Assert(getString(char1Got.value).trimAscii() == getString(char1.value).trimAscii())
                @Assert(getString(varchar1Got.value) == getString(varchar1.value))
                @Assert(getString(clob1Got.value) == getString(clob1.value))
                @Assert(getString(blob1Got.value) == bytesToString(blob1.value))
                @Assert(getString(boolean1Got.value)[0] == getString(boolean1.value)[0])
                @Assert(getString(tinyint1Got.value) == getString(tinyint1.value))
                @Assert(getString(smallint1Got.value) == getString(smallint1.value))
                @Assert(getString(integer1Got.value) == getString(integer1.value))
                @Assert(getString(bigint1Got.value) == getString(bigint1.value))
                @Assert(getString(real1Got.value) == getString(real1.value))
                @Assert(getString(double1Got.value) == getString(double1.value))
                var date1GotTime = DateTime.parse(getString(date1Got.value), "yyyy-MM-dd HH:mm:ss")
                var date1Time = DateTime.parse(getString(date1.value) + " 00:00:00", "yyyy-MM-dd HH:mm:ss")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                var time1GotTime = DateTime.parse("1970-01-01 " + getString(time1Got.value), "yyyy-MM-dd HH:mm:ss")
                var time1Time = DateTime.parse("1970-01-01 " + getString(time1.value), "yyyy-MM-dd HH:mm:ss")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                var timetz1GotTime = DateTime.parse("1970-01-01 " + getString(timetz1Got.value), "yyyy-MM-dd HH:mm:ssO")
                var timetz1Time = DateTime.parse("1970-01-01 " + getString(timetz1.value), "yyyy-MM-dd HH:mm:ssO")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                @Assert(getString(timestamp1Got.value) == getString(timestamp1.value))
                @Assert(getString(interval1Got.value) == getString(interval1.value) + " days")
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlClob(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "clob1"
            var char1bas = ByteArrayStream()
            char1bas.write(char1value.toArray())
            var char1 = SqlClob(char1bas)
            let varchar1value = "clob2"
            var varchar1bas = ByteArrayStream()
            varchar1bas.write(varchar1value.toArray())
            var varchar1 = SqlClob(varchar1bas)
            var varchar1querybas = ByteArrayStream()
            varchar1querybas.write(varchar1value.toArray())
            var varchar1query = SqlClob(varchar1querybas)
            var clob1value = "clob3"
            var clob1bas = ByteArrayStream()
            clob1bas.write(clob1value.toArray())
            var clob1 = SqlClob(clob1bas)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("clobgc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1bas = ByteArrayStream()
            boolean1bas.write(boolean1value.toArray())
            var boolean1 = SqlClob(boolean1bas)
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlClob(tinyint1bas)
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlClob(smallint1bas)
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlClob(integer1bas)
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlClob(bigint1bas)
            var real1value = 19.0f32
            var real1bas = ByteArrayStream()
            real1bas.write(real1value.toBits().toBeBytes())
            var real1 = SqlClob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(double1value.toBits().toBeBytes())
            var double1 = SqlClob(double1bas)
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456", "yyyy-MM-dd HH:mm:ss SS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = ByteArrayStream()
            var char1Got = SqlClob(tmp)
            var varchar1Got = SqlClob(tmp)
            var clob1Got = SqlClob(tmp)
            var blob1Got = SqlClob(tmp)
            var boolean1Got = SqlClob(tmp)
            var tinyint1Got = SqlClob(tmp)
            var smallint1Got = SqlClob(tmp)
            var integer1Got = SqlClob(tmp)
            var bigint1Got = SqlClob(tmp)
            var real1Got = SqlClob(tmp)
            var double1Got = SqlClob(tmp)
            var date1Got = SqlClob(tmp)
            var time1Got = SqlClob(tmp)
            var timetz1Got = SqlClob(tmp)
            var timestamp1Got = SqlClob(tmp)
            var interval1Got = SqlClob(tmp)
            let queryResult = statement.query(varchar1query)
            let buffer = Array<Byte>(10000, item: 0)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                var tmpcmpstr = inputStreamToStringMax1024(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = inputStreamToStringMax1024(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = inputStreamToStringMax1024(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = inputStreamToStringMax1024(blob1Got.value)
                println("${tmpcmpstr}==${bytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == bytesToString(blob1.value))
                tmpcmpstr = inputStreamToStringMax1024(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = inputStreamToStringMax1024(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = inputStreamToStringMax1024(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = inputStreamToStringMax1024(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = inputStreamToStringMax1024(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = inputStreamToStringMax1024(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = inputStreamToStringMax1024(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var varchar1querybas2 = ByteArrayStream()
            varchar1querybas2.write(varchar1value.toArray())
            var varchar1query2 = SqlClob(varchar1querybas2)
            statement.query(varchar1query2)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlNullableClob(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "nullableclob1"
            var char1bas = ByteArrayStream()
            char1bas.write(char1value.toArray())
            var char1 = SqlNullableClob(char1bas)
            let varchar1value = "nullableclob2"
            var varchar1bas = ByteArrayStream()
            varchar1bas.write(varchar1value.toArray())
            var varchar1 = SqlNullableClob(varchar1bas)
            var varchar1querybas = ByteArrayStream()
            varchar1querybas.write(varchar1value.toArray())
            var varchar1query = SqlNullableClob(varchar1querybas)
            var clob1value = "nullableclob3"
            var clob1bas = ByteArrayStream()
            clob1bas.write(clob1value.toArray())
            var clob1 = SqlNullableClob(clob1bas)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("nullableclobgc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1bas = ByteArrayStream()
            boolean1bas.write(boolean1value.toArray())
            var boolean1 = SqlNullableClob(boolean1bas)
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlNullableClob(tinyint1bas)
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlNullableClob(smallint1bas)
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlNullableClob(integer1bas)
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlNullableClob(bigint1bas)
            var real1value = 19.0f32
            var real1bas = ByteArrayStream()
            real1bas.write(real1value.toBits().toBeBytes())
            var real1 = SqlNullableClob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(double1value.toBits().toBeBytes())
            var double1 = SqlNullableClob(double1bas)
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = ByteArrayStream()
            var char1Got = SqlNullableClob(tmp)
            var varchar1Got = SqlNullableClob(tmp)
            var clob1Got = SqlNullableClob(tmp)
            var blob1Got = SqlNullableClob(tmp)
            var boolean1Got = SqlNullableClob(tmp)
            var tinyint1Got = SqlNullableClob(tmp)
            var smallint1Got = SqlNullableClob(tmp)
            var integer1Got = SqlNullableClob(tmp)
            var bigint1Got = SqlNullableClob(tmp)
            var real1Got = SqlNullableClob(tmp)
            var double1Got = SqlNullableClob(tmp)
            var date1Got = SqlNullableClob(tmp)
            var time1Got = SqlNullableClob(tmp)
            var timetz1Got = SqlNullableClob(tmp)
            var timestamp1Got = SqlNullableClob(tmp)
            var interval1Got = SqlNullableClob(tmp)
            let queryResult = statement.query(varchar1query)
            let buffer = Array<Byte>(10000, item: 0)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                var tmpcmpstr = inputStreamToStringMax1024(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = inputStreamToStringMax1024(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = inputStreamToStringMax1024(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = inputStreamToStringMax1024(blob1Got.value)
                println("${tmpcmpstr}==${bytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == bytesToString(blob1.value))
                tmpcmpstr = inputStreamToStringMax1024(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = inputStreamToStringMax1024(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = inputStreamToStringMax1024(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = inputStreamToStringMax1024(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = inputStreamToStringMax1024(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = inputStreamToStringMax1024(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = inputStreamToStringMax1024(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = inputStreamToStringMax1024(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var varchar1querybas2 = ByteArrayStream()
            varchar1querybas2.write(varchar1value.toArray())
            var varchar1query2 = SqlNullableClob(varchar1querybas2)
            statement.query(varchar1query2)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlBinary(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "binary1"
            var char1 = SqlBinary(char1value.toArray())
            let varchar1value = "binary2"
            var varchar1 = SqlBinary(varchar1value.toArray())
            var clob1value = "binary3"
            var clob1 = SqlBinary(clob1value.toArray())
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("binarygc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1 = SqlBinary(boolean1value.toArray())
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlBinary(tinyint1bas.readToEnd())
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlBinary(smallint1bas.readToEnd())
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlBinary(integer1bas.readToEnd())
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlBinary(bigint1bas.readToEnd())
            var real1value = 19.0f32
            var real1 = SqlBinary(real1value.toBits().toBeBytes())
            var double1value = 20.0f64
            var double1 = SqlBinary(double1value.toBits().toBeBytes())
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = Array<Byte>()
            var char1Got = SqlBinary(tmp)
            var varchar1Got = SqlBinary(tmp)
            var clob1Got = SqlBinary(tmp)
            var blob1Got = SqlBinary(tmp)
            var boolean1Got = SqlBinary(tmp)
            var tinyint1Got = SqlBinary(tmp)
            var smallint1Got = SqlBinary(tmp)
            var integer1Got = SqlBinary(tmp)
            var bigint1Got = SqlBinary(tmp)
            var real1Got = SqlBinary(tmp)
            var double1Got = SqlBinary(tmp)
            var date1Got = SqlBinary(tmp)
            var time1Got = SqlBinary(tmp)
            var timetz1Got = SqlBinary(tmp)
            var timestamp1Got = SqlBinary(tmp)
            var interval1Got = SqlBinary(tmp)
            let queryResult = statement.query(varchar1)
            let buffer = Array<Byte>(10000, item: 0)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                var tmpcmpstr = bytesToString(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = bytesToString(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = bytesToString(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = bytesToString(blob1Got.value)
                println("${tmpcmpstr}==${bytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == bytesToString(blob1.value))
                tmpcmpstr = bytesToString(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = bytesToString(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = bytesToString(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = bytesToString(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = bytesToString(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = bytesToString(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = bytesToString(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = bytesToString(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = bytesToString(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = bytesToString(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = bytesToString(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = bytesToString(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlNullableBinary(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "nullablebinary1"
            var char1 = SqlNullableBinary(char1value.toArray())
            let varchar1value = "nullablebinary2"
            var varchar1 = SqlNullableBinary(varchar1value.toArray())
            var clob1value = "nullablebinary3"
            var clob1 = SqlNullableBinary(clob1value.toArray())
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlNullableBinary("nullablebinarygc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1 = SqlNullableBinary(boolean1value.toArray())
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlNullableBinary(tinyint1bas.readToEnd())
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlNullableBinary(smallint1bas.readToEnd())
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlNullableBinary(integer1bas.readToEnd())
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlNullableBinary(bigint1bas.readToEnd())
            var real1value = 19.0f32
            var real1 = SqlNullableBinary(real1value.toBits().toBeBytes())
            var double1value = 20.0f64
            var double1 = SqlNullableBinary(double1value.toBits().toBeBytes())
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = Array<Byte>()
            var char1Got = SqlNullableBinary(tmp)
            var varchar1Got = SqlNullableBinary(tmp)
            var clob1Got = SqlNullableBinary(tmp)
            var blob1Got = SqlNullableBinary(tmp)
            var boolean1Got = SqlNullableBinary(tmp)
            var tinyint1Got = SqlNullableBinary(tmp)
            var smallint1Got = SqlNullableBinary(tmp)
            var integer1Got = SqlNullableBinary(tmp)
            var bigint1Got = SqlNullableBinary(tmp)
            var real1Got = SqlNullableBinary(tmp)
            var double1Got = SqlNullableBinary(tmp)
            var date1Got = SqlNullableBinary(tmp)
            var time1Got = SqlNullableBinary(tmp)
            var timetz1Got = SqlNullableBinary(tmp)
            var timestamp1Got = SqlNullableBinary(tmp)
            var interval1Got = SqlNullableBinary(tmp)
            let queryResult = statement.query(varchar1)
            let buffer = Array<Byte>(10000, item: 0)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                var tmpcmpstr = opBytesToString(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = opBytesToString(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = opBytesToString(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = opBytesToString(blob1Got.value)
                println("${tmpcmpstr}==${opBytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == opBytesToString(blob1.value))
                tmpcmpstr = opBytesToString(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = opBytesToString(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = opBytesToString(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = opBytesToString(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = opBytesToString(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = opBytesToString(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = opBytesToString(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = opBytesToString(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = opBytesToString(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = opBytesToString(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = opBytesToString(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = opBytesToString(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlVarBinary(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "varbinary1"
            var char1 = SqlVarBinary(char1value.toArray())
            let varchar1value = "varbinary2"
            var varchar1 = SqlVarBinary(varchar1value.toArray())
            var clob1value = "varbinary3"
            var clob1 = SqlVarBinary(clob1value.toArray())
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlVarBinary("varbinarygc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1 = SqlVarBinary(boolean1value.toArray())
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlVarBinary(tinyint1bas.readToEnd())
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlVarBinary(smallint1bas.readToEnd())
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlVarBinary(integer1bas.readToEnd())
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlVarBinary(bigint1bas.readToEnd())
            var real1value = 19.0f32
            var real1 = SqlVarBinary(real1value.toBits().toBeBytes())
            var double1value = 20.0f64
            var double1 = SqlVarBinary(double1value.toBits().toBeBytes())
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = Array<Byte>()
            var char1Got = SqlVarBinary(tmp)
            var varchar1Got = SqlVarBinary(tmp)
            var clob1Got = SqlVarBinary(tmp)
            var blob1Got = SqlVarBinary(tmp)
            var boolean1Got = SqlVarBinary(tmp)
            var tinyint1Got = SqlVarBinary(tmp)
            var smallint1Got = SqlVarBinary(tmp)
            var integer1Got = SqlVarBinary(tmp)
            var bigint1Got = SqlVarBinary(tmp)
            var real1Got = SqlVarBinary(tmp)
            var double1Got = SqlVarBinary(tmp)
            var date1Got = SqlVarBinary(tmp)
            var time1Got = SqlVarBinary(tmp)
            var timetz1Got = SqlVarBinary(tmp)
            var timestamp1Got = SqlVarBinary(tmp)
            var interval1Got = SqlVarBinary(tmp)
            let queryResult = statement.query(varchar1)
            let buffer = Array<Byte>(10000, item: 0)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                var tmpcmpstr = bytesToString(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = bytesToString(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = bytesToString(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = bytesToString(blob1Got.value)
                println("${tmpcmpstr}==${bytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == bytesToString(blob1.value))
                tmpcmpstr = bytesToString(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = bytesToString(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = bytesToString(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = bytesToString(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = bytesToString(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = bytesToString(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = bytesToString(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = bytesToString(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = bytesToString(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = bytesToString(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = bytesToString(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = bytesToString(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlNullableVarBinary(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "nullablevarbinary1"
            var char1 = SqlNullableVarBinary(char1value.toArray())
            let varchar1value = "nullablevarbinary2"
            var varchar1 = SqlNullableVarBinary(varchar1value.toArray())
            var clob1value = "nullablevarbinary3"
            var clob1 = SqlNullableVarBinary(clob1value.toArray())
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlNullableVarBinary("nullablevarbinarygc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1 = SqlNullableVarBinary(boolean1value.toArray())
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlNullableVarBinary(tinyint1bas.readToEnd())
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlNullableVarBinary(smallint1bas.readToEnd())
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlNullableVarBinary(integer1bas.readToEnd())
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlNullableVarBinary(bigint1bas.readToEnd())
            var real1value = 19.0f32
            var real1 = SqlNullableVarBinary(real1value.toBits().toBeBytes())
            var double1value = 20.0f64
            var double1 = SqlNullableVarBinary(double1value.toBits().toBeBytes())
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
            var updateresult = statement.update(
                char1,
                varchar1,
                clob1,
                blob1,
                boolean1,
                tinyint1,
                smallint1,
                integer1,
                bigint1,
                real1,
                double1,
                date1,
                time1,
                timetz1,
                timestamp1,
                interval1
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = Array<Byte>()
            var char1Got = SqlNullableVarBinary(tmp)
            var varchar1Got = SqlNullableVarBinary(tmp)
            var clob1Got = SqlNullableVarBinary(tmp)
            var blob1Got = SqlNullableVarBinary(tmp)
            var boolean1Got = SqlNullableVarBinary(tmp)
            var tinyint1Got = SqlNullableVarBinary(tmp)
            var smallint1Got = SqlNullableVarBinary(tmp)
            var integer1Got = SqlNullableVarBinary(tmp)
            var bigint1Got = SqlNullableVarBinary(tmp)
            var real1Got = SqlNullableVarBinary(tmp)
            var double1Got = SqlNullableVarBinary(tmp)
            var date1Got = SqlNullableVarBinary(tmp)
            var time1Got = SqlNullableVarBinary(tmp)
            var timetz1Got = SqlNullableVarBinary(tmp)
            var timestamp1Got = SqlNullableVarBinary(tmp)
            var interval1Got = SqlNullableVarBinary(tmp)
            let queryResult = statement.query(varchar1)
            let buffer = Array<Byte>(10000, item: 0)
            var count = 0
            while (queryResult.next(
                    char1Got,
                    varchar1Got,
                    clob1Got,
                    blob1Got,
                    boolean1Got,
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    bigint1Got,
                    real1Got,
                    double1Got,
                    date1Got,
                    time1Got,
                    timetz1Got,
                    timestamp1Got,
                    interval1Got
                )) {
                var tmpcmpstr = opBytesToString(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = opBytesToString(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = opBytesToString(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = opBytesToString(blob1Got.value)
                println("${tmpcmpstr}==${opBytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == opBytesToString(blob1.value))
                tmpcmpstr = opBytesToString(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = opBytesToString(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = opBytesToString(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = opBytesToString(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = opBytesToString(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = opBytesToString(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = opBytesToString(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = opBytesToString(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = opBytesToString(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = opBytesToString(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = opBytesToString(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = opBytesToString(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    func inputStreamToStringMax1024(inputStream: InputStream): String {
        var buf = Array<Byte>(1024, item: 0)
        var readlen = inputStream.read(buf)
        return bytesToString(buf, 0, readlen)
    }

    func inputStreamToStringMax1024(inputStream: ?InputStream): String {
        match (inputStream) {
            case Some(v) =>
                var buf = Array<Byte>(1024, item: 0)
                var readlen = v.read(buf)
                return bytesToString(buf, 0, readlen)
            case _ => return "<NONE>"
        }
    }

    func intervalToString(duration: Duration) {
        var seconds = duration.toSeconds()
        let days = seconds / Duration.day.toSeconds()
        seconds -= days * Duration.day.toSeconds()
        let hours = seconds / Duration.hour.toSeconds()
        seconds -= hours * Duration.hour.toSeconds()
        let minutes = seconds / Duration.minute.toSeconds()
        seconds -= minutes * Duration.minute.toSeconds()
        return "${days} days ${hours}:${minutes}:${seconds}"
    }

    func opBytesToString(u8arr: ?Array<UInt8>): String {
        match (u8arr) {
            case Some(v) => return bytesToString(v)
            case _ => return "<NONE>"
        }
    }

    func doubleEquals(double1: Float64, double2: Float64): Bool {
        return (double1 == double2) || ((double2 - 0.01 < double1) && (double1 < double2 + 0.01)) || ((double1 - 0.01 <
            double2) && (double2 < double1 + 0.01))
    }

    func getString(str: ?String): String {
        match (str) {
            case Some(v) => return v
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?Bool): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?UInt8): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?Int8): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?UInt16): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?Int16): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?UInt32): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?Int32): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?Int64): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?UInt64): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getString(b: ?Float32): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getFloat32(b: ?Float32): Float32 {
        match (b) {
            case Some(v) => return v
            case _ => return 0.0f32
        }
    }

    func getString(b: ?Float64): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getFloat64(b: ?Float64): Float64 {
        match (b) {
            case Some(v) => return v
            case _ => return 0.0f64
        }
    }

    func getString(b: ?DateTime): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getDateTime(b: ?DateTime): DateTime {
        match (b) {
            case Some(v) => return v
            case _ => return DateTime.ofEpoch(second: 0, nanosecond: 0)
        }
    }

    func getString(b: ?Duration): String {
        match (b) {
            case Some(v) => return v.toString()
            case _ => return "<NONE>"
        }
    }

    func getDuration(b: ?Duration): Duration {
        match (b) {
            case Some(v) => return v
            case _ => return Duration.second * 0
        }
    }

    func parseDurationStr2(str: String): Duration {
        // 格式: Pyear-month-dayThour:minute:second
        var ret = Duration.second
        try {
            let pStr = "P"
            var pIndexOption = str.indexOf(pStr)
            var pIndex = -1
            match (pIndexOption) {
                case Some(v) => pIndex = v
                case None => ()
            }
            let tStr = "T"
            var tIndexOption = str.indexOf(tStr)
            var tIndex = -1
            match (tIndexOption) {
                case Some(v) => tIndex = v
                case None => ()
            }
            if ((pIndex == -1) && (tIndex == -1)) {
                throw SqlException("the format is not a PX-X-XTX:X:X interval format")
            }
            var year = 0i32
            var month = 0i32
            var day = 0i32
            var hour = 0i32
            var minute = 0i32
            var second = 0i32
            if (pIndex != -1) {
                var ymd = str
                if (tIndex != -1) {
                    ymd = ymd[0..Int64(tIndex)]
                }
                ymd = ymd[Int64(pIndex + 1)..].trimAscii()
                var ymdarr = ymd.split("-", 3)
                if (ymdarr.size > 0) {
                    year = Int32.parse(ymdarr[0].trimAscii())
                }
                if (ymdarr.size > 1) {
                    month = Int32.parse(ymdarr[1].trimAscii())
                }
                if (ymdarr.size > 2) {
                    day = Int32.parse(ymdarr[2].trimAscii())
                }
            }
            if (tIndex != -1) {
                var hms = str[Int64(tIndex + 1)..].trimAscii()
                var hmsarr = hms.split(":", 3)
                if (hmsarr.size > 0) {
                    hour = Int32.parse(hmsarr[0].trimAscii())
                }
                if (hmsarr.size > 1) {
                    minute = Int32.parse(hmsarr[1].trimAscii())
                }
                if (hmsarr.size > 2) {
                    second = Int32.parse(hmsarr[2].trimAscii())
                }
            }
            // 没找到ISO-8601中一年几天和一月几天的描述，暂时以一年365天、一个月30天来计算
            ret = Duration.day * Int64(year) * 365 + Duration.day * Int64(month) * 30 + Duration.day * Int64(day) +
                Duration.hour * Int64(hour) + Duration.minute * Int64(minute) + Duration.second * Int64(second)
        } catch (ex: Exception) {
            throw SqlException("cannot parse duration ${str}: ${ex.toString()}")
        }
        return ret
    }
}
