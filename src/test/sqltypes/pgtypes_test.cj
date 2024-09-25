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

package test.sqltypes

from std import unittest.*
from std import unittest.testmacro.*
from std import database.sql.*
from std import io.*
from std import time.*
from std import format.*
from std import convert.*
import driver.*
import num.*
import utils.{bytesToString, BytesExtension, getEnvString, loadDefaultEnv}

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
            real1bas.write(Float32Bits(real1value).to_be_bytes())
            var real1 = SqlClob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(Float64Bits(double1value).to_be_bytes())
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
            real1bas.write(Float32Bits(real1value).to_be_bytes())
            var real1 = SqlNullableClob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(Float64Bits(double1value).to_be_bytes())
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
            var real1 = SqlBinary(Float32Bits(real1value).to_be_bytes())
            var double1value = 20.0f64
            var double1 = SqlBinary(Float64Bits(double1value).to_be_bytes())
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
            var real1 = SqlNullableBinary(Float32Bits(real1value).to_be_bytes())
            var double1value = 20.0f64
            var double1 = SqlNullableBinary(Float64Bits(double1value).to_be_bytes())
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
            var real1 = SqlVarBinary(Float32Bits(real1value).to_be_bytes())
            var double1value = 20.0f64
            var double1 = SqlVarBinary(Float64Bits(double1value).to_be_bytes())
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
            var real1 = SqlNullableVarBinary(Float32Bits(real1value).to_be_bytes())
            var double1value = 20.0f64
            var double1 = SqlNullableVarBinary(Float64Bits(double1value).to_be_bytes())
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

    @TestCase
    func testSqlBlob(): Unit {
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
            let char1value = "blob1"
            var char1bas = ByteArrayStream()
            char1bas.write(char1value.toArray())
            var char1 = SqlBlob(char1bas)
            let varchar1value = "blob2"
            var varchar1bas = ByteArrayStream()
            varchar1bas.write(varchar1value.toArray())
            var varchar1 = SqlBlob(varchar1bas)
            var varchar1querybas = ByteArrayStream()
            varchar1querybas.write(varchar1value.toArray())
            var varchar1query = SqlBlob(varchar1querybas)
            var clob1value = "blob3"
            var clob1bas = ByteArrayStream()
            clob1bas.write(clob1value.toArray())
            var clob1 = SqlBlob(clob1bas)
            var blob1value = "blobgc4"
            var blob1bas = ByteArrayStream()
            blob1bas.write(blob1value.toArray())
            var blob1 = SqlBlob(blob1bas)
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1bas = ByteArrayStream()
            boolean1bas.write(boolean1value.toArray())
            var boolean1 = SqlBlob(boolean1bas)
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlBlob(tinyint1bas)
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlBlob(smallint1bas)
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlBlob(integer1bas)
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
            var bigint1 = SqlBlob(bigint1bas)
            var real1value = 19.0f32
            var real1bas = ByteArrayStream()
            real1bas.write(Float32Bits(real1value).to_be_bytes())
            var real1 = SqlBlob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(Float64Bits(double1value).to_be_bytes())
            var double1 = SqlBlob(double1bas)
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
            var char1Got = SqlBlob(tmp)
            var varchar1Got = SqlBlob(tmp)
            var clob1Got = SqlBlob(tmp)
            var blob1Got = SqlBlob(tmp)
            var boolean1Got = SqlBlob(tmp)
            var tinyint1Got = SqlBlob(tmp)
            var smallint1Got = SqlBlob(tmp)
            var integer1Got = SqlBlob(tmp)
            var bigint1Got = SqlBlob(tmp)
            var real1Got = SqlBlob(tmp)
            var double1Got = SqlBlob(tmp)
            var date1Got = SqlBlob(tmp)
            var time1Got = SqlBlob(tmp)
            var timetz1Got = SqlBlob(tmp)
            var timestamp1Got = SqlBlob(tmp)
            var interval1Got = SqlBlob(tmp)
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
                println("${tmpcmpstr}==${blob1value}")
                @Assert(tmpcmpstr.trimAscii() == blob1value)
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
            var varchar1query2 = SqlBlob(varchar1querybas2)
            statement.query(varchar1query2)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlNullableBlob(): Unit {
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
            let char1value = "nullableblob1"
            var char1bas = ByteArrayStream()
            char1bas.write(char1value.toArray())
            var char1 = SqlNullableBlob(char1bas)
            let varchar1value = "nullableblob2"
            var varchar1bas = ByteArrayStream()
            varchar1bas.write(varchar1value.toArray())
            var varchar1 = SqlNullableBlob(varchar1bas)
            var varchar1querybas = ByteArrayStream()
            varchar1querybas.write(varchar1value.toArray())
            var varchar1query = SqlNullableBlob(varchar1querybas)
            var clob1value = "nullableblob3"
            var clob1bas = ByteArrayStream()
            clob1bas.write(clob1value.toArray())
            var clob1 = SqlNullableBlob(clob1bas)
            var blob1value = "nullableblobgc4"
            var blob1bas = ByteArrayStream()
            blob1bas.write(blob1value.toArray())
            var blob1 = SqlNullableBlob(blob1bas)
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1bas = ByteArrayStream()
            boolean1bas.write(boolean1value.toArray())
            var boolean1 = SqlNullableBlob(boolean1bas)
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlNullableBlob(tinyint1bas)
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlNullableBlob(smallint1bas)
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlNullableBlob(integer1bas)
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
            var bigint1 = SqlNullableBlob(bigint1bas)
            var real1value = 19.0f32
            var real1bas = ByteArrayStream()
            real1bas.write(Float32Bits(real1value).to_be_bytes())
            var real1 = SqlNullableBlob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(Float64Bits(double1value).to_be_bytes())
            var double1 = SqlNullableBlob(double1bas)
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
            var char1Got = SqlNullableBlob(tmp)
            var varchar1Got = SqlNullableBlob(tmp)
            var clob1Got = SqlNullableBlob(tmp)
            var blob1Got = SqlNullableBlob(tmp)
            var boolean1Got = SqlNullableBlob(tmp)
            var tinyint1Got = SqlNullableBlob(tmp)
            var smallint1Got = SqlNullableBlob(tmp)
            var integer1Got = SqlNullableBlob(tmp)
            var bigint1Got = SqlNullableBlob(tmp)
            var real1Got = SqlNullableBlob(tmp)
            var double1Got = SqlNullableBlob(tmp)
            var date1Got = SqlNullableBlob(tmp)
            var time1Got = SqlNullableBlob(tmp)
            var timetz1Got = SqlNullableBlob(tmp)
            var timestamp1Got = SqlNullableBlob(tmp)
            var interval1Got = SqlNullableBlob(tmp)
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
                println("${tmpcmpstr}==${blob1value}")
                @Assert(tmpcmpstr.trimAscii() == blob1value)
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
            var varchar1query2 = SqlNullableBlob(varchar1querybas2)
            statement.query(varchar1query2)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlBool(): Unit {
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
            var char1 = SqlBool(true)
            var varchar1 = SqlBool(false)
            var clob1 = SqlBool(true)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1".toArray())
            var boolean1 = SqlBool(false)
            var tinyint1 = SqlBool(true)
            var smallint1 = SqlBool(false)
            var integer1 = SqlBool(true)
            var bigint1 = SqlBool(false)
            var real1 = SqlBool(true)
            var double1 = SqlBool(true)
            // 时间使用SqlBool无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 99237)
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
            var char1Got = SqlBool(false)
            var varchar1Got = SqlBool(false)
            var clob1Got = SqlBool(false)
            var blob1Got = SqlBool(false)
            var boolean1Got = SqlBool(false)
            var tinyint1Got = SqlBool(false)
            var smallint1Got = SqlBool(false)
            var integer1Got = SqlBool(false)
            var bigint1Got = SqlBool(false)
            var real1Got = SqlBool(false)
            var double1Got = SqlBool(false)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == (bytesToString(blob1.value) == "1").toString())
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableBool(): Unit {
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
            var char1 = SqlNullableBool(false)
            var varchar1 = SqlNullableBool(true)
            var clob1 = SqlNullableBool(true)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1".toArray())
            var boolean1 = SqlNullableBool(false)
            var tinyint1 = SqlNullableBool(true)
            var smallint1 = SqlNullableBool(false)
            var integer1 = SqlNullableBool(true)
            var bigint1 = SqlNullableBool(false)
            var real1 = SqlNullableBool(true)
            var double1 = SqlNullableBool(true)
            // 时间使用SqlNullableBool无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 99237)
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
            var char1Got = SqlNullableBool(false)
            var varchar1Got = SqlNullableBool(false)
            var clob1Got = SqlNullableBool(false)
            var blob1Got = SqlNullableBool(false)
            var boolean1Got = SqlNullableBool(false)
            var tinyint1Got = SqlNullableBool(false)
            var smallint1Got = SqlNullableBool(false)
            var integer1Got = SqlNullableBool(false)
            var bigint1Got = SqlNullableBool(false)
            var real1Got = SqlNullableBool(false)
            var double1Got = SqlNullableBool(false)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${getString(char1Got.value).trimAscii()} == ${getString(char1.value).trimAscii()}");
                @Assert(getString(char1Got.value).trimAscii() == getString(char1.value).trimAscii())
                println("${getString(varchar1Got.value)} == ${getString(varchar1.value)}");
                @Assert(getString(varchar1Got.value) == getString(varchar1.value))
                println("${getString(clob1Got.value)} == ${getString(clob1.value)}");
                @Assert(getString(clob1Got.value) == getString(clob1.value))
                println("${getString(blob1Got.value)} == ${bytesToString(blob1.value)}");
                @Assert(getString(blob1Got.value) == (bytesToString(blob1.value) == "1").toString())
                println("${getString(boolean1Got.value)[0] } == ${getString(boolean1.value)[0]}");
                @Assert(getString(boolean1Got.value)[0] == getString(boolean1.value)[0])
                println("${getString(tinyint1Got.value)} == ${getString(tinyint1.value)}");
                @Assert(getString(tinyint1Got.value) == getString(tinyint1.value))
                println("${getString(smallint1Got.value)} == ${getString(smallint1.value)}");
                @Assert(getString(smallint1Got.value) == getString(smallint1.value))
                println("${getString(integer1Got.value)} == ${getString(integer1.value)}");
                @Assert(getString(integer1Got.value) == getString(integer1.value))
                println("${getString(bigint1Got.value)} == ${getString(bigint1.value)}");
                @Assert(getString(bigint1Got.value) == getString(bigint1.value))
                println("${getString(real1Got.value)} == ${getString(real1.value)}");
                @Assert(getString(real1Got.value) == getString(real1.value))
                println("${getString(double1Got.value)} == ${getString(double1.value)}");
                @Assert(getString(double1Got.value) == getString(double1.value))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlByte(): Unit {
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
            var char1 = SqlByte(127i8)
            var varchar1 = SqlByte(-128i8)
            var clob1 = SqlByte(0i8)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("11".toArray())
            var boolean1 = SqlByte(1i8)
            var tinyint1 = SqlByte(126i8)
            var smallint1 = SqlByte(-2i8)
            var integer1 = SqlByte(-127i8)
            var bigint1 = SqlByte(101i8)
            var real1 = SqlByte(108i8)
            var double1 = SqlByte(118i8)
            // 时间使用SqlByte无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            var char1Got = SqlByte(0i8)
            var varchar1Got = SqlByte(0i8)
            var clob1Got = SqlByte(0i8)
            var blob1Got = SqlByte(0i8)
            var boolean1Got = SqlByte(0i8)
            var tinyint1Got = SqlByte(0i8)
            var smallint1Got = SqlByte(0i8)
            var integer1Got = SqlByte(0i8)
            var bigint1Got = SqlByte(0i8)
            var real1Got = SqlByte(0i8)
            var double1Got = SqlByte(0i8)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableByte(): Unit {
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
            var char1 = SqlNullableByte(126i8)
            var varchar1 = SqlNullableByte(-126i8)
            var clob1 = SqlNullableByte(0i8)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("11".toArray())
            var boolean1 = SqlNullableByte(1i8)
            var tinyint1 = SqlNullableByte(126i8)
            var smallint1 = SqlNullableByte(-2i8)
            var integer1 = SqlNullableByte(-127i8)
            var bigint1 = SqlNullableByte(101i8)
            var real1 = SqlNullableByte(108i8)
            var double1 = SqlNullableByte(118i8)
            // 时间使用SqlNullableByte无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            var char1Got = SqlNullableByte(0i8)
            var varchar1Got = SqlNullableByte(0i8)
            var clob1Got = SqlNullableByte(0i8)
            var blob1Got = SqlNullableByte(0i8)
            var boolean1Got = SqlNullableByte(0i8)
            var tinyint1Got = SqlNullableByte(0i8)
            var smallint1Got = SqlNullableByte(0i8)
            var integer1Got = SqlNullableByte(0i8)
            var bigint1Got = SqlNullableByte(0i8)
            var real1Got = SqlNullableByte(0i8)
            var double1Got = SqlNullableByte(0i8)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${getString(char1Got.value).trimAscii()} == ${getString(char1.value).trimAscii()}");
                @Assert(getString(char1Got.value).trimAscii() == getString(char1.value).trimAscii())
                println("${getString(varchar1Got.value)} == ${getString(varchar1.value)}");
                @Assert(getString(varchar1Got.value) == getString(varchar1.value))
                println("${getString(clob1Got.value)} == ${getString(clob1.value)}");
                @Assert(getString(clob1Got.value) == getString(clob1.value))
                println("${getString(blob1Got.value)} == ${bytesToString(blob1.value)}");
                @Assert(getString(blob1Got.value) == bytesToString(blob1.value))
                println("${getString(boolean1Got.value)[0] } == ${getString(boolean1.value)[0]}");
                @Assert(getString(boolean1Got.value)[0] == getString(boolean1.value)[0])
                println("${getString(tinyint1Got.value)} == ${getString(tinyint1.value)}");
                @Assert(getString(tinyint1Got.value) == getString(tinyint1.value))
                println("${getString(smallint1Got.value)} == ${getString(smallint1.value)}");
                @Assert(getString(smallint1Got.value) == getString(smallint1.value))
                println("${getString(integer1Got.value)} == ${getString(integer1.value)}");
                @Assert(getString(integer1Got.value) == getString(integer1.value))
                println("${getString(bigint1Got.value)} == ${getString(bigint1.value)}");
                @Assert(getString(bigint1Got.value) == getString(bigint1.value))
                println("${getString(real1Got.value)} == ${getString(real1.value)}");
                @Assert(getString(real1Got.value) == getString(real1.value))
                println("${getString(double1Got.value)} == ${getString(double1.value)}");
                @Assert(getString(double1Got.value) == getString(double1.value))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlSmallInt(): Unit {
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
            var char1 = SqlSmallInt(32767i16)
            var varchar1 = SqlSmallInt(-32768i16)
            var clob1 = SqlSmallInt(8987i16)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("11879".toArray())
            var boolean1 = SqlSmallInt(1i16)
            var tinyint1 = SqlSmallInt(126i16)
            var smallint1 = SqlSmallInt(-2i16)
            var integer1 = SqlSmallInt(-127i16)
            var bigint1 = SqlSmallInt(101i16)
            var real1 = SqlSmallInt(108i16)
            var double1 = SqlSmallInt(118i16)
            // 时间使用SqlSmallInt无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            var char1Got = SqlSmallInt(0i16)
            var varchar1Got = SqlSmallInt(0i16)
            var clob1Got = SqlSmallInt(0i16)
            var blob1Got = SqlSmallInt(0i16)
            var boolean1Got = SqlSmallInt(0i16)
            var tinyint1Got = SqlSmallInt(0i16)
            var smallint1Got = SqlSmallInt(0i16)
            var integer1Got = SqlSmallInt(0i16)
            var bigint1Got = SqlSmallInt(0i16)
            var real1Got = SqlSmallInt(0i16)
            var double1Got = SqlSmallInt(0i16)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableSmallInt(): Unit {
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
            var char1 = SqlNullableSmallInt(32766i16)
            var varchar1 = SqlNullableSmallInt(-32766i16)
            var clob1 = SqlNullableSmallInt(8987i16)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("11879".toArray())
            var boolean1 = SqlNullableSmallInt(1i16)
            var tinyint1 = SqlNullableSmallInt(126i16)
            var smallint1 = SqlNullableSmallInt(-2i16)
            var integer1 = SqlNullableSmallInt(-127i16)
            var bigint1 = SqlNullableSmallInt(101i16)
            var real1 = SqlNullableSmallInt(108i16)
            var double1 = SqlNullableSmallInt(118i16)
            // 时间使用SqlNullableSmallInt无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            var char1Got = SqlNullableSmallInt(0i16)
            var varchar1Got = SqlNullableSmallInt(0i16)
            var clob1Got = SqlNullableSmallInt(0i16)
            var blob1Got = SqlNullableSmallInt(0i16)
            var boolean1Got = SqlNullableSmallInt(0i16)
            var tinyint1Got = SqlNullableSmallInt(0i16)
            var smallint1Got = SqlNullableSmallInt(0i16)
            var integer1Got = SqlNullableSmallInt(0i16)
            var bigint1Got = SqlNullableSmallInt(0i16)
            var real1Got = SqlNullableSmallInt(0i16)
            var double1Got = SqlNullableSmallInt(0i16)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${getString(char1Got.value).trimAscii()} == ${getString(char1.value).trimAscii()}");
                @Assert(getString(char1Got.value).trimAscii() == getString(char1.value).trimAscii())
                println("${getString(varchar1Got.value)} == ${getString(varchar1.value)}");
                @Assert(getString(varchar1Got.value) == getString(varchar1.value))
                println("${getString(clob1Got.value)} == ${getString(clob1.value)}");
                @Assert(getString(clob1Got.value) == getString(clob1.value))
                println("${getString(blob1Got.value)} == ${bytesToString(blob1.value)}");
                @Assert(getString(blob1Got.value) == bytesToString(blob1.value))
                println("${getString(boolean1Got.value)[0] } == ${getString(boolean1.value)[0]}");
                @Assert(getString(boolean1Got.value)[0] == getString(boolean1.value)[0])
                println("${getString(tinyint1Got.value)} == ${getString(tinyint1.value)}");
                @Assert(getString(tinyint1Got.value) == getString(tinyint1.value))
                println("${getString(smallint1Got.value)} == ${getString(smallint1.value)}");
                @Assert(getString(smallint1Got.value) == getString(smallint1.value))
                println("${getString(integer1Got.value)} == ${getString(integer1.value)}");
                @Assert(getString(integer1Got.value) == getString(integer1.value))
                println("${getString(bigint1Got.value)} == ${getString(bigint1.value)}");
                @Assert(getString(bigint1Got.value) == getString(bigint1.value))
                println("${getString(real1Got.value)} == ${getString(real1.value)}");
                @Assert(getString(real1Got.value) == getString(real1.value))
                println("${getString(double1Got.value)} == ${getString(double1.value)}");
                @Assert(getString(double1Got.value) == getString(double1.value))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlInteger(): Unit {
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
            var char1 = SqlInteger(2147483647i32)
            var varchar1 = SqlInteger(-2147483648i32)
            var clob1 = SqlInteger(899987i32)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1189779".toArray())
            var boolean1 = SqlInteger(1i32)
            var tinyint1 = SqlInteger(125i32)
            var smallint1 = SqlInteger(-2i32)
            var integer1 = SqlInteger(-1278981989i32)
            var bigint1 = SqlInteger(1089177811i32)
            var real1 = SqlInteger(10891i32)
            var double1 = SqlInteger(879789891i32)
            // 时间使用SqlInteger无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            var char1Got = SqlInteger(0i32)
            var varchar1Got = SqlInteger(0i32)
            var clob1Got = SqlInteger(0i32)
            var blob1Got = SqlInteger(0i32)
            var boolean1Got = SqlInteger(0i32)
            var tinyint1Got = SqlInteger(0i32)
            var smallint1Got = SqlInteger(0i32)
            var integer1Got = SqlInteger(0i32)
            var bigint1Got = SqlInteger(0i32)
            var real1Got = SqlInteger(0i32)
            var double1Got = SqlInteger(0i32)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableInteger(): Unit {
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
            var char1 = SqlNullableInteger(2147483646i32)
            var varchar1 = SqlNullableInteger(-2147483646i32)
            var clob1 = SqlNullableInteger(899987i32)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1189779".toArray())
            var boolean1 = SqlNullableInteger(1i32)
            var tinyint1 = SqlNullableInteger(125i32)
            var smallint1 = SqlNullableInteger(-2i32)
            var integer1 = SqlNullableInteger(-1278981989i32)
            var bigint1 = SqlNullableInteger(1089177811i32)
            var real1 = SqlNullableInteger(10891i32)
            var double1 = SqlNullableInteger(879789891i32)
            // 时间使用SqlNullableInteger无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            var char1Got = SqlNullableInteger(0i32)
            var varchar1Got = SqlNullableInteger(0i32)
            var clob1Got = SqlNullableInteger(0i32)
            var blob1Got = SqlNullableInteger(0i32)
            var boolean1Got = SqlNullableInteger(0i32)
            var tinyint1Got = SqlNullableInteger(0i32)
            var smallint1Got = SqlNullableInteger(0i32)
            var integer1Got = SqlNullableInteger(0i32)
            var bigint1Got = SqlNullableInteger(0i32)
            var real1Got = SqlNullableInteger(0i32)
            var double1Got = SqlNullableInteger(0i32)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${getString(char1Got.value).trimAscii()} == ${getString(char1.value).trimAscii()}");
                @Assert(getString(char1Got.value).trimAscii() == getString(char1.value).trimAscii())
                println("${getString(varchar1Got.value)} == ${getString(varchar1.value)}");
                @Assert(getString(varchar1Got.value) == getString(varchar1.value))
                println("${getString(clob1Got.value)} == ${getString(clob1.value)}");
                @Assert(getString(clob1Got.value) == getString(clob1.value))
                println("${getString(blob1Got.value)} == ${bytesToString(blob1.value)}");
                @Assert(getString(blob1Got.value) == bytesToString(blob1.value))
                println("${getString(boolean1Got.value)[0] } == ${getString(boolean1.value)[0]}");
                @Assert(getString(boolean1Got.value)[0] == getString(boolean1.value)[0])
                println("${getString(tinyint1Got.value)} == ${getString(tinyint1.value)}");
                @Assert(getString(tinyint1Got.value) == getString(tinyint1.value))
                println("${getString(smallint1Got.value)} == ${getString(smallint1.value)}");
                @Assert(getString(smallint1Got.value) == getString(smallint1.value))
                println("${getString(integer1Got.value)} == ${getString(integer1.value)}");
                @Assert(getString(integer1Got.value) == getString(integer1.value))
                println("${getString(bigint1Got.value)} == ${getString(bigint1.value)}");
                @Assert(getString(bigint1Got.value) == getString(bigint1.value))
                println("${getString(real1Got.value)} == ${getString(real1.value)}");
                @Assert(getString(real1Got.value) == getString(real1.value))
                println("${getString(double1Got.value)} == ${getString(double1.value)}");
                @Assert(getString(double1Got.value) == getString(double1.value))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlBigInt(): Unit {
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
            var char1 = SqlBigInt(9223372036854775807i64)
            var varchar1 = SqlBigInt(-9223372036854775808i64)
            var clob1 = SqlBigInt(89998711135i64)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1189909889779".toArray())
            var boolean1 = SqlBigInt(1i64)
            var tinyint1 = SqlBigInt(123i64)
            var smallint1 = SqlBigInt(-21i64)
            var integer1 = SqlBigInt(-1988979i64)
            var bigint1 = SqlBigInt(1089178977811i64)
            var real1 = SqlBigInt(90891i64)
            var double1 = SqlBigInt(98981987781891i64)
            // 时间使用SqlBigInt无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            var char1Got = SqlBigInt(0i64)
            var varchar1Got = SqlBigInt(0i64)
            var clob1Got = SqlBigInt(0i64)
            var blob1Got = SqlBigInt(0i64)
            var boolean1Got = SqlBigInt(0i64)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlBigInt(0i64)
            var double1Got = SqlBigInt(0i64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableBigInt(): Unit {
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
            var char1 = SqlNullableBigInt(9223372036854775806i64)
            var varchar1 = SqlNullableBigInt(-9223372036854775806i64)
            var clob1 = SqlNullableBigInt(89998711135i64)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1189909889779".toArray())
            var boolean1 = SqlNullableBigInt(1i64)
            var tinyint1 = SqlNullableBigInt(123i64)
            var smallint1 = SqlNullableBigInt(-21i64)
            var integer1 = SqlNullableBigInt(-1988979i64)
            var bigint1 = SqlNullableBigInt(1089178977811i64)
            var real1 = SqlNullableBigInt(90891i64)
            var double1 = SqlNullableBigInt(98981987781891i64)
            // 时间使用SqlNullableBigInt无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            var char1Got = SqlNullableBigInt(0i64)
            var varchar1Got = SqlNullableBigInt(0i64)
            var clob1Got = SqlNullableBigInt(0i64)
            var blob1Got = SqlNullableBigInt(0i64)
            var boolean1Got = SqlNullableBigInt(0i64)
            var tinyint1Got = SqlNullableBigInt(0i64)
            var smallint1Got = SqlNullableBigInt(0i64)
            var integer1Got = SqlNullableBigInt(0i64)
            var bigint1Got = SqlNullableBigInt(0i64)
            var real1Got = SqlNullableBigInt(0i64)
            var double1Got = SqlNullableBigInt(0i64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${getString(char1Got.value).trimAscii()} == ${getString(char1.value).trimAscii()}");
                @Assert(getString(char1Got.value).trimAscii() == getString(char1.value).trimAscii())
                println("${getString(varchar1Got.value)} == ${getString(varchar1.value)}");
                @Assert(getString(varchar1Got.value) == getString(varchar1.value))
                println("${getString(clob1Got.value)} == ${getString(clob1.value)}");
                @Assert(getString(clob1Got.value) == getString(clob1.value))
                println("${getString(blob1Got.value)} == ${bytesToString(blob1.value)}");
                @Assert(getString(blob1Got.value) == bytesToString(blob1.value))
                println("${getString(boolean1Got.value).toString()[0] } == ${getString(boolean1.value).toString()[0]}");
                @Assert(getString(boolean1Got.value).toString()[0] == getString(boolean1.value).toString()[0])
                println("${getString(tinyint1Got.value)} == ${getString(tinyint1.value)}");
                @Assert(getString(tinyint1Got.value) == getString(tinyint1.value))
                println("${getString(smallint1Got.value)} == ${getString(smallint1.value)}");
                @Assert(getString(smallint1Got.value) == getString(smallint1.value))
                println("${getString(integer1Got.value)} == ${getString(integer1.value)}");
                @Assert(getString(integer1Got.value) == getString(integer1.value))
                println("${getString(bigint1Got.value)} == ${getString(bigint1.value)}");
                @Assert(getString(bigint1Got.value) == getString(bigint1.value))
                println("${getString(real1Got.value)} == ${getString(real1.value)}");
                @Assert(getString(real1Got.value) == getString(real1.value))
                println("${getString(double1Got.value)} == ${getString(double1.value)}");
                @Assert(getString(double1Got.value) == getString(double1.value))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlReal(): Unit {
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
            var char1 = SqlReal(999.999f32)
            var varchar1 = SqlReal(-999.999f32)
            var clob1 = SqlReal(89112.3f32)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("8871.8".toArray())
            // SqlReal不支持转换为boolean以及整数
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(908.91f32)
            var double1 = SqlReal(98.9819f32)
            // 时间使用SqlReal无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 9998237)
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
            var char1Got = SqlReal(0.0f32)
            var varchar1Got = SqlReal(0.0f32)
            var clob1Got = SqlReal(0.0f32)
            var blob1Got = SqlReal(0.0f32)
            var boolean1Got = SqlReal(0.0f32)
            var tinyint1Got = SqlReal(0.0f32)
            var smallint1Got = SqlReal(0.0f32)
            var integer1Got = SqlReal(0.0f32)
            var bigint1Got = SqlReal(0.0f32)
            var real1Got = SqlReal(0.0f32)
            var double1Got = SqlReal(0.0f32)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(char1Got.value), Float64.parse(char1.value.toString().trimAscii())))
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(varchar1Got.value), Float64.parse(varchar1.value.toString())))
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(clob1Got.value), Float64.parse(clob1.value.toString().trimAscii())))
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(doubleEquals(Float64(blob1Got.value), Float64.parse(bytesToString(blob1.value))))
                println("${boolean1Got.value != 0.0} == ${boolean1.value}");
                @Assert((boolean1Got.value != 0.0) == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Float32(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(doubleEquals(Float64(smallint1Got.value), Float64(smallint1.value)))
                println("${Int32(integer1Got.value).toString()} == ${integer1.value}");
                @Assert(doubleEquals(Float64(integer1Got.value), Float64(integer1.value)))
                println("${Int64(bigint1Got.value).toString()} == ${bigint1.value}");
                @Assert(doubleEquals(Float64(bigint1Got.value), Float64(bigint1.value)))
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableReal(): Unit {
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
            var char1 = SqlNullableReal(999.996f32)
            var varchar1 = SqlNullableReal(-999.996f32)
            var clob1 = SqlNullableReal(89112.3f32)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("8871.8".toArray())
            // SqlNullableReal不支持转换为boolean以及整数
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlNullableReal(908.91f32)
            var double1 = SqlNullableReal(98.9819f32)
            // 时间使用SqlNullableReal无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 9998237)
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
            var char1Got = SqlNullableReal(0.0f32)
            var varchar1Got = SqlNullableReal(0.0f32)
            var clob1Got = SqlNullableReal(0.0f32)
            var blob1Got = SqlNullableReal(0.0f32)
            var boolean1Got = SqlNullableReal(0.0f32)
            var tinyint1Got = SqlNullableReal(0.0f32)
            var smallint1Got = SqlNullableReal(0.0f32)
            var integer1Got = SqlNullableReal(0.0f32)
            var bigint1Got = SqlNullableReal(0.0f32)
            var real1Got = SqlNullableReal(0.0f32)
            var double1Got = SqlNullableReal(0.0f32)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${getString(char1Got.value).trimAscii()} == ${getString(char1.value).trimAscii()}");
                @Assert(doubleEquals(Float64(getFloat32(char1Got.value)), Float64.parse(getString(char1.value).trimAscii())))
                println("${getString(varchar1Got.value)} == ${getString(varchar1.value)}");
                @Assert(doubleEquals(Float64(getFloat32(varchar1Got.value)), Float64.parse(getString(varchar1.value))))
                println("${getString(clob1Got.value)} == ${getString(clob1.value)}");
                @Assert(doubleEquals(Float64(getFloat32(clob1Got.value)), Float64.parse(getString(clob1.value))))
                println("${getString(blob1Got.value)} == ${bytesToString(blob1.value)}");
                @Assert(doubleEquals(Float64(getFloat32(blob1Got.value)), Float64.parse(bytesToString(blob1.value))))
                println("${getFloat32(boolean1Got.value) != 0.0} == ${boolean1.value}");
                @Assert((getFloat32(boolean1Got.value) != 0.0) == boolean1.value)
                println("${getString(tinyint1Got.value)} == ${tinyint1.value}");
                @Assert(getFloat32(tinyint1Got.value) == Float32(tinyint1.value))
                println("${getString(smallint1Got.value)} == ${smallint1.value}");
                @Assert(doubleEquals(Float64(getFloat32(smallint1Got.value)), Float64(smallint1.value)))
                println("${getString(integer1Got.value)} == ${integer1.value}");
                @Assert(doubleEquals(Float64(getFloat32(integer1Got.value)), Float64(integer1.value)))
                println("${getString(bigint1Got.value)} == ${bigint1.value}");
                @Assert(doubleEquals(Float64(getFloat32(bigint1Got.value)), Float64(bigint1.value)))
                println("${getString(real1Got.value)} == ${getString(real1.value)}");
                @Assert(doubleEquals(Float64(getFloat32(real1Got.value)), Float64(getFloat32(real1.value))))
                println("${getString(double1Got.value)} == ${getString(double1.value)}");
                @Assert(doubleEquals(Float64(getFloat32(double1Got.value)), Float64(getFloat32(double1.value))))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlDouble(): Unit {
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
            var char1 = SqlDouble(999999999.999999f64)
            var varchar1 = SqlDouble(-999999999.999999f64)
            var clob1 = SqlDouble(8918928791212.3f64)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("8878918791.84".toArray())
            // SqlDouble不支持转换为boolean以及整数
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlDouble(909.91f64)
            var double1 = SqlDouble(9571781818.9819f64)
            // 时间使用SqlDouble无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 9998237)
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
            var char1Got = SqlDouble(0.0f64)
            var varchar1Got = SqlDouble(0.0f64)
            var clob1Got = SqlDouble(0.0f64)
            var blob1Got = SqlDouble(0.0f64)
            var boolean1Got = SqlDouble(0.0f64)
            var tinyint1Got = SqlDouble(0.0f64)
            var smallint1Got = SqlDouble(0.0f64)
            var integer1Got = SqlDouble(0.0f64)
            var bigint1Got = SqlDouble(0.0f64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(char1Got.value), Float64.parse(char1.value.toString().trimAscii())))
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(varchar1Got.value), Float64.parse(varchar1.value.toString())))
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(clob1Got.value), Float64.parse(clob1.value.toString().trimAscii())))
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(doubleEquals(Float64(blob1Got.value), Float64.parse(bytesToString(blob1.value))))
                println("${boolean1Got.value != 0.0} == ${boolean1.value}");
                @Assert((boolean1Got.value != 0.0) == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Float64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(doubleEquals(Float64(smallint1Got.value), Float64(smallint1.value)))
                println("${Int32(integer1Got.value).toString()} == ${integer1.value}");
                @Assert(doubleEquals(Float64(integer1Got.value), Float64(integer1.value)))
                println("${Int64(bigint1Got.value).toString()} == ${bigint1.value}");
                @Assert(doubleEquals(Float64(bigint1Got.value), Float64(bigint1.value)))
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableDouble(): Unit {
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
            var char1 = SqlNullableDouble(999999999.999996f64)
            var varchar1 = SqlNullableDouble(-999999999.999996f64)
            var clob1 = SqlNullableDouble(8918928791212.3f64)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("8878918791.84".toArray())
            // SqlNullableDouble不支持转换为boolean以及整数
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlNullableDouble(909.91f64)
            var double1 = SqlNullableDouble(9571781818.9819f64)
            // 时间使用SqlNullableDouble无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 9998237)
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
            var char1Got = SqlNullableDouble(0.0f64)
            var varchar1Got = SqlNullableDouble(0.0f64)
            var clob1Got = SqlNullableDouble(0.0f64)
            var blob1Got = SqlNullableDouble(0.0f64)
            var boolean1Got = SqlNullableDouble(0.0f64)
            var tinyint1Got = SqlNullableDouble(0.0f64)
            var smallint1Got = SqlNullableDouble(0.0f64)
            var integer1Got = SqlNullableDouble(0.0f64)
            var bigint1Got = SqlNullableDouble(0.0f64)
            var real1Got = SqlNullableDouble(0.0f64)
            var double1Got = SqlNullableDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(doubleEquals(getFloat64(char1Got.value), getFloat64(char1.value)))
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(doubleEquals(getFloat64(varchar1Got.value), getFloat64(varchar1.value)))
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(doubleEquals(getFloat64(clob1Got.value), getFloat64(clob1.value)))
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(doubleEquals(getFloat64(blob1Got.value), Float64.parse(bytesToString(blob1.value))))
                println("${boolean1Got.value != 0.0} == ${boolean1.value}");
                @Assert((boolean1Got.value != 0.0) == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Float64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(doubleEquals(getFloat64(smallint1Got.value), Float64(smallint1.value)))
                println("${getString(integer1Got.value)} == ${integer1.value}");
                @Assert(doubleEquals(getFloat64(integer1Got.value), Float64(integer1.value)))
                println("${getString(bigint1Got.value)} == ${bigint1.value}");
                @Assert(doubleEquals(getFloat64(bigint1Got.value), Float64(bigint1.value)))
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(getFloat64(real1Got.value), getFloat64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(getFloat64(double1Got.value), getFloat64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlDate(): Unit {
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
            var char1 = SqlDate(DateTime.parse("2024-01-08", "yyyy-MM-dd"))
            var varchar1 = SqlDate(DateTime.parse("2024-02-09", "yyyy-MM-dd"))
            var clob1 = SqlDate(DateTime.parse("2024-03-19", "yyyy-MM-dd"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("2023-04-21".toArray())
            // SqlDate与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            var date1tmp = DateTime.parse("2019-11-12", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlDate(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlDate(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlDate(timestamp1tmp)
            // SqlDate与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 18237)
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
            var char1Got = SqlDate(DateTime.now())
            var varchar1Got = SqlDate(DateTime.now())
            var clob1Got = SqlDate(DateTime.now())
            var blob1Got = SqlDate(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlDate(DateTime.now())
            var timetz1Got = SqlDate(DateTime.now())
            var timestamp1Got = SqlDate(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.year == char1.value.year)
                @Assert(char1Got.value.month == char1.value.month)
                @Assert(char1Got.value.dayOfMonth == char1.value.dayOfMonth)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.year == varchar1.value.year)
                @Assert(varchar1Got.value.month == varchar1.value.month)
                @Assert(varchar1Got.value.dayOfMonth == varchar1.value.dayOfMonth)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.year == clob1.value.year)
                @Assert(clob1Got.value.month == clob1.value.month)
                @Assert(clob1Got.value.dayOfMonth == clob1.value.dayOfMonth)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = DateTime.parse(bytesToString(blob1.value), "yyyy-MM-dd")
                @Assert(blob1Got.value.year == datetimetmp.year)
                @Assert(blob1Got.value.month == datetimetmp.month)
                @Assert(blob1Got.value.dayOfMonth == datetimetmp.dayOfMonth)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableDate(): Unit {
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
            var char1 = SqlNullableDate(DateTime.parse("2023-11-08", "yyyy-MM-dd"))
            var varchar1 = SqlNullableDate(DateTime.parse("2021-12-09", "yyyy-MM-dd"))
            var clob1 = SqlNullableDate(DateTime.parse("2024-03-19", "yyyy-MM-dd"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("2023-04-21".toArray())
            // SqlNullableDate与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            var date1tmp = DateTime.parse("2019-11-12", "yyyy-MM-dd")
            var date1 = SqlNullableDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlNullableDate(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlNullableDate(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlNullableDate(timestamp1tmp)
            // SqlNullableDate与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 18237)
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
            var char1Got = SqlNullableDate(DateTime.now())
            var varchar1Got = SqlNullableDate(DateTime.now())
            var clob1Got = SqlNullableDate(DateTime.now())
            var blob1Got = SqlNullableDate(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlNullableDate(DateTime.now())
            var time1Got = SqlNullableDate(DateTime.now())
            var timetz1Got = SqlNullableDate(DateTime.now())
            var timestamp1Got = SqlNullableDate(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(getDateTime(char1Got.value).year == getDateTime(char1.value).year)
                @Assert(getDateTime(char1Got.value).month == getDateTime(char1.value).month)
                @Assert(getDateTime(char1Got.value).dayOfMonth == getDateTime(char1.value).dayOfMonth)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(getDateTime(varchar1Got.value).year == getDateTime(varchar1.value).year)
                @Assert(getDateTime(varchar1Got.value).month == getDateTime(varchar1.value).month)
                @Assert(getDateTime(varchar1Got.value).dayOfMonth == getDateTime(varchar1.value).dayOfMonth)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(getDateTime(clob1Got.value).year == getDateTime(clob1.value).year)
                @Assert(getDateTime(clob1Got.value).month == getDateTime(clob1.value).month)
                @Assert(getDateTime(clob1Got.value).dayOfMonth == getDateTime(clob1.value).dayOfMonth)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = DateTime.parse(bytesToString(blob1.value), "yyyy-MM-dd")
                @Assert(getDateTime(blob1Got.value).year == datetimetmp.year)
                @Assert(getDateTime(blob1Got.value).month == datetimetmp.month)
                @Assert(getDateTime(blob1Got.value).dayOfMonth == datetimetmp.dayOfMonth)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(getDateTime(date1Got.value).year == getDateTime(date1.value).year)
                @Assert(getDateTime(date1Got.value).month == getDateTime(date1.value).month)
                @Assert(getDateTime(date1Got.value).dayOfMonth == getDateTime(date1.value).dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(getDateTime(time1Got.value).hour == getDateTime(time1.value).hour)
                @Assert(getDateTime(time1Got.value).minute == getDateTime(time1.value).minute)
                @Assert(getDateTime(time1Got.value).second == getDateTime(time1.value).second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(getDateTime(timetz1Got.value).hour == getDateTime(timetz1.value).hour)
                @Assert(getDateTime(timetz1Got.value).minute == getDateTime(timetz1.value).minute)
                @Assert(getDateTime(timetz1Got.value).second == getDateTime(timetz1.value).second)
                @Assert(getDateTime(timetz1Got.value).zoneId == getDateTime(timetz1.value).zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                //@Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlTime(): Unit {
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
            var char1 = SqlTime(DateTime.parse("2020-12-02 09:18:23", "yyyy-MM-dd HH:mm:ss"))
            var varchar1 = SqlTime(DateTime.parse("2020-12-02 19:28:33.312", "yyyy-MM-dd HH:mm:ss.S"))
            var clob1 = SqlTime(DateTime.parse("2020-12-02 21:58:53.651712", "yyyy-MM-dd HH:mm:ss.SS"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("22:31:41.31242".toArray())
            // SqlTime与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            // SqlDate和SqlTime转换无意义
            var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 126456", "yyyy-MM-dd HH:mm:ss SS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223466 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlTime(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlTime(timestamp1tmp)
            // SqlTime与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 28237)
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
            var char1Got = SqlTime(DateTime.now())
            var varchar1Got = SqlTime(DateTime.now())
            var clob1Got = SqlTime(DateTime.now())
            var blob1Got = SqlTime(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTime(DateTime.now())
            var timestamp1Got = SqlTime(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.hour == char1.value.hour)
                @Assert(char1Got.value.minute == char1.value.minute)
                @Assert(char1Got.value.second == char1.value.second)
                @Assert(char1Got.value.nanosecond == char1.value.nanosecond)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.hour == varchar1.value.hour)
                @Assert(varchar1Got.value.minute == varchar1.value.minute)
                @Assert(varchar1Got.value.second == varchar1.value.second)
                @Assert(varchar1Got.value.nanosecond == varchar1.value.nanosecond)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.hour == clob1.value.hour)
                @Assert(clob1Got.value.minute == clob1.value.minute)
                @Assert(clob1Got.value.second == clob1.value.second)
                @Assert(clob1Got.value.nanosecond == clob1.value.nanosecond)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = bytesToDateTime(blob1.value)
                @Assert(blob1Got.value.hour == datetimetmp.hour)
                @Assert(blob1Got.value.minute == datetimetmp.minute)
                @Assert(blob1Got.value.second == datetimetmp.second)
                @Assert(blob1Got.value.nanosecond == datetimetmp.nanosecond)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                println("${time1Got.value.nanosecond} == ${time1.value.nanosecond}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                @Assert(time1Got.value.nanosecond == time1.value.nanosecond)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.nanosecond == timetz1.value.nanosecond)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                println("${timestamp1Got.value.nanosecond} == ${timestamp1.value.nanosecond}");
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                @Assert(timestamp1Got.value.nanosecond == timestamp1.value.nanosecond)
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableTime(): Unit {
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
            var char1 = SqlNullableTime(DateTime.parse("2010-12-02 09:18:23", "yyyy-MM-dd HH:mm:ss"))
            var varchar1 = SqlNullableTime(DateTime.parse("2011-11-12 19:28:33.312", "yyyy-MM-dd HH:mm:ss.S"))
            var clob1 = SqlNullableTime(DateTime.parse("2020-12-02 21:58:53.651712", "yyyy-MM-dd HH:mm:ss.SS"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("22:31:41.31242".toArray())
            // SqlNullableTime与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            // SqlDate和SqlNullableTime转换无意义
            var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 126456", "yyyy-MM-dd HH:mm:ss SS")
            var time1 = SqlNullableTime(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223466 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlNullableTime(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlNullableTime(timestamp1tmp)
            // SqlNullableTime与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 28237)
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
            var char1Got = SqlNullableTime(DateTime.now())
            var varchar1Got = SqlNullableTime(DateTime.now())
            var clob1Got = SqlNullableTime(DateTime.now())
            var blob1Got = SqlNullableTime(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlNullableTime(DateTime.now())
            var timetz1Got = SqlNullableTime(DateTime.now())
            var timestamp1Got = SqlNullableTime(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(getDateTime(char1Got.value).hour == getDateTime(char1.value).hour)
                @Assert(getDateTime(char1Got.value).minute == getDateTime(char1.value).minute)
                @Assert(getDateTime(char1Got.value).second == getDateTime(char1.value).second)
                @Assert(getDateTime(char1Got.value).nanosecond == getDateTime(char1.value).nanosecond)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(getDateTime(varchar1Got.value).hour == getDateTime(varchar1.value).hour)
                @Assert(getDateTime(varchar1Got.value).minute == getDateTime(varchar1.value).minute)
                @Assert(getDateTime(varchar1Got.value).second == getDateTime(varchar1.value).second)
                @Assert(getDateTime(varchar1Got.value).nanosecond == getDateTime(varchar1.value).nanosecond)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(getDateTime(clob1Got.value).hour == getDateTime(clob1.value).hour)
                @Assert(getDateTime(clob1Got.value).minute == getDateTime(clob1.value).minute)
                @Assert(getDateTime(clob1Got.value).second == getDateTime(clob1.value).second)
                @Assert(getDateTime(clob1Got.value).nanosecond == getDateTime(clob1.value).nanosecond)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = bytesToDateTime(blob1.value)
                @Assert(getDateTime(blob1Got.value).hour == datetimetmp.hour)
                @Assert(getDateTime(blob1Got.value).minute == datetimetmp.minute)
                @Assert(getDateTime(blob1Got.value).second == datetimetmp.second)
                @Assert(getDateTime(blob1Got.value).nanosecond == datetimetmp.nanosecond)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                println("${getDateTime(time1Got.value).nanosecond} == ${getDateTime(time1.value).nanosecond}");
                @Assert(getDateTime(time1Got.value).hour == getDateTime(time1.value).hour)
                @Assert(getDateTime(time1Got.value).minute == getDateTime(time1.value).minute)
                @Assert(getDateTime(time1Got.value).second == getDateTime(time1.value).second)
                @Assert(getDateTime(time1Got.value).nanosecond == getDateTime(time1.value).nanosecond)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(getDateTime(timetz1Got.value).hour == getDateTime(timetz1.value).hour)
                @Assert(getDateTime(timetz1Got.value).minute == getDateTime(timetz1.value).minute)
                @Assert(getDateTime(timetz1Got.value).second == getDateTime(timetz1.value).second)
                @Assert(getDateTime(timetz1Got.value).nanosecond == getDateTime(timetz1.value).nanosecond)
                @Assert(getDateTime(timetz1Got.value).zoneId == getDateTime(timetz1.value).zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                println("${getDateTime(timestamp1Got.value).nanosecond} == ${getDateTime(timestamp1.value).nanosecond}");
                //@Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                @Assert(getDateTime(timestamp1Got.value).nanosecond == getDateTime(timestamp1.value).nanosecond)
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlTimeTz(): Unit {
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
            var char1 = SqlTimeTz(DateTime.parse("2020-12-02 09:18:23 +01", "yyyy-MM-dd HH:mm:ss O"))
            var varchar1 = SqlTimeTz(DateTime.parse("2023-02-02 19:28:33.312 +02", "yyyy-MM-dd HH:mm:ss.S O"))
            var clob1 = SqlTimeTz(DateTime.parse("2020-12-02 21:58:53.651712 +03", "yyyy-MM-dd HH:mm:ss.SS O"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("22:31:41.31242+04".toArray())
            // SqlTimeTz与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            // SqlDate和SqlTimeTz转换无意义
            var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 126456 +05", "yyyy-MM-dd HH:mm:ss SS O")
            var time1 = SqlTimeTz(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223466 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlTimeTz(timestamp1tmp)
            // SqlTimeTz与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 28237)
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
            var char1Got = SqlTimeTz(DateTime.now())
            var varchar1Got = SqlTimeTz(DateTime.now())
            var clob1Got = SqlTimeTz(DateTime.now())
            var blob1Got = SqlTimeTz(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTimeTz(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimeTz(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.hour == char1.value.hour)
                @Assert(char1Got.value.minute == char1.value.minute)
                @Assert(char1Got.value.second == char1.value.second)
                @Assert(char1Got.value.nanosecond == char1.value.nanosecond)
                @Assert(char1Got.value.zoneId == char1.value.zoneId)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.hour == varchar1.value.hour)
                @Assert(varchar1Got.value.minute == varchar1.value.minute)
                @Assert(varchar1Got.value.second == varchar1.value.second)
                @Assert(varchar1Got.value.nanosecond == varchar1.value.nanosecond)
                @Assert(varchar1Got.value.zoneId == varchar1.value.zoneId)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.hour == clob1.value.hour)
                @Assert(clob1Got.value.minute == clob1.value.minute)
                @Assert(clob1Got.value.second == clob1.value.second)
                @Assert(clob1Got.value.nanosecond == clob1.value.nanosecond)
                @Assert(clob1Got.value.zoneId == clob1.value.zoneId)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = bytesToDateTime(blob1.value)
                @Assert(blob1Got.value.hour == datetimetmp.hour)
                @Assert(blob1Got.value.minute == datetimetmp.minute)
                @Assert(blob1Got.value.second == datetimetmp.second)
                @Assert(blob1Got.value.nanosecond == datetimetmp.nanosecond)
                @Assert(blob1Got.value.zoneId == datetimetmp.zoneId)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                println("${time1Got.value.nanosecond} == ${time1.value.nanosecond}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                @Assert(time1Got.value.nanosecond == time1.value.nanosecond)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.nanosecond == timetz1.value.nanosecond)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                println("${timestamp1Got.value.nanosecond} == ${timestamp1.value.nanosecond}");
                //@Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                @Assert(timestamp1Got.value.nanosecond == timestamp1.value.nanosecond)
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableTimeTz(): Unit {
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
            var char1 = SqlNullableTimeTz(DateTime.parse("2020-12-02 09:18:23 +01", "yyyy-MM-dd HH:mm:ss O"))
            var varchar1 = SqlNullableTimeTz(DateTime.parse("2023-02-02 19:28:33.312 +02", "yyyy-MM-dd HH:mm:ss.S O"))
            var clob1 = SqlNullableTimeTz(DateTime.parse("2020-12-02 21:58:53.651712 +03", "yyyy-MM-dd HH:mm:ss.SS O"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("22:31:41.31242+04".toArray())
            // SqlNullableTimeTz与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            // SqlDate和SqlNullableTimeTz转换无意义
            var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 126456 +05", "yyyy-MM-dd HH:mm:ss SS O")
            var time1 = SqlNullableTimeTz(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223466 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlNullableTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlNullableTimeTz(timestamp1tmp)
            // SqlNullableTimeTz与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 28237)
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
            var char1Got = SqlNullableTimeTz(DateTime.now())
            var varchar1Got = SqlNullableTimeTz(DateTime.now())
            var clob1Got = SqlNullableTimeTz(DateTime.now())
            var blob1Got = SqlNullableTimeTz(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlNullableTimeTz(DateTime.now())
            var timetz1Got = SqlNullableTimeTz(DateTime.now())
            var timestamp1Got = SqlNullableTimeTz(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(getDateTime(char1Got.value).hour == getDateTime(char1.value).hour)
                @Assert(getDateTime(char1Got.value).minute == getDateTime(char1.value).minute)
                @Assert(getDateTime(char1Got.value).second == getDateTime(char1.value).second)
                @Assert(getDateTime(char1Got.value).nanosecond == getDateTime(char1.value).nanosecond)
                @Assert(getDateTime(char1Got.value).zoneId == getDateTime(char1.value).zoneId)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(getDateTime(varchar1Got.value).hour == getDateTime(varchar1.value).hour)
                @Assert(getDateTime(varchar1Got.value).minute == getDateTime(varchar1.value).minute)
                @Assert(getDateTime(varchar1Got.value).second == getDateTime(varchar1.value).second)
                @Assert(getDateTime(varchar1Got.value).nanosecond == getDateTime(varchar1.value).nanosecond)
                @Assert(getDateTime(varchar1Got.value).zoneId == getDateTime(varchar1.value).zoneId)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(getDateTime(clob1Got.value).hour == getDateTime(clob1.value).hour)
                @Assert(getDateTime(clob1Got.value).minute == getDateTime(clob1.value).minute)
                @Assert(getDateTime(clob1Got.value).second == getDateTime(clob1.value).second)
                @Assert(getDateTime(clob1Got.value).nanosecond == getDateTime(clob1.value).nanosecond)
                @Assert(getDateTime(clob1Got.value).zoneId == getDateTime(clob1.value).zoneId)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = bytesToDateTime(blob1.value)
                @Assert(getDateTime(blob1Got.value).hour == datetimetmp.hour)
                @Assert(getDateTime(blob1Got.value).minute == datetimetmp.minute)
                @Assert(getDateTime(blob1Got.value).second == datetimetmp.second)
                @Assert(getDateTime(blob1Got.value).nanosecond == datetimetmp.nanosecond)
                @Assert(getDateTime(blob1Got.value).zoneId == datetimetmp.zoneId)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(getDateTime(date1Got.value).year == getDateTime(date1.value).year)
                @Assert(getDateTime(date1Got.value).month == getDateTime(date1.value).month)
                @Assert(getDateTime(date1Got.value).dayOfMonth == getDateTime(date1.value).dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                println("${getDateTime(time1Got.value).nanosecond} == ${getDateTime(time1.value).nanosecond}");
                @Assert(getDateTime(time1Got.value).hour == getDateTime(time1.value).hour)
                @Assert(getDateTime(time1Got.value).minute == getDateTime(time1.value).minute)
                @Assert(getDateTime(time1Got.value).second == getDateTime(time1.value).second)
                @Assert(getDateTime(time1Got.value).nanosecond == getDateTime(time1.value).nanosecond)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(getDateTime(timetz1Got.value).hour == getDateTime(timetz1.value).hour)
                @Assert(getDateTime(timetz1Got.value).minute == getDateTime(timetz1.value).minute)
                @Assert(getDateTime(timetz1Got.value).second == getDateTime(timetz1.value).second)
                @Assert(getDateTime(timetz1Got.value).nanosecond == getDateTime(timetz1.value).nanosecond)
                @Assert(getDateTime(timetz1Got.value).zoneId == getDateTime(timetz1.value).zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                println("${getDateTime(timestamp1Got.value).nanosecond} == ${getDateTime(timestamp1.value).nanosecond}");
                //@Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                @Assert(getDateTime(timestamp1Got.value).nanosecond == getDateTime(timestamp1.value).nanosecond)
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlTimestamp(): Unit {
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
            var char1 = SqlTimestamp(DateTime.parse("2024-01-02 19:18:23 +01", "yyyy-MM-dd HH:mm:ss O"))
            var varchar1 = SqlTimestamp(DateTime.parse("2024-04-04 19:28:33.312 +02", "yyyy-MM-dd HH:mm:ss.S O"))
            var clob1 = SqlTimestamp(DateTime.parse("2023-12-02 21:58:53.651712 +03", "yyyy-MM-dd HH:mm:ss.SS O"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("2024-08-09 22:31:41.31242+04".toArray())
            // SqlTimestamp与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
            var date1 = SqlTimestamp(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 126456 +05", "yyyy-MM-dd HH:mm:ss SS O")
            var time1 = SqlTimestamp(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223466 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlTimestamp(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            // SqlTimestamp与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 28237)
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
            var char1Got = SqlTimestamp(DateTime.now())
            var varchar1Got = SqlTimestamp(DateTime.now())
            var clob1Got = SqlTimestamp(DateTime.now())
            var blob1Got = SqlTimestamp(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlTimestamp(DateTime.now())
            var time1Got = SqlTimestamp(DateTime.now())
            var timetz1Got = SqlTimestamp(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value.year == char1.value.year)
                @Assert(char1Got.value.month == char1.value.month)
                @Assert(char1Got.value.dayOfMonth == char1.value.dayOfMonth)
                @Assert(char1Got.value.hour == char1.value.hour)
                @Assert(char1Got.value.minute == char1.value.minute)
                @Assert(char1Got.value.second == char1.value.second)
                @Assert(char1Got.value.nanosecond == char1.value.nanosecond)
                @Assert(char1Got.value.zoneId == char1.value.zoneId)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.year == varchar1.value.year)
                @Assert(varchar1Got.value.month == varchar1.value.month)
                @Assert(varchar1Got.value.dayOfMonth == varchar1.value.dayOfMonth)
                @Assert(varchar1Got.value.hour == varchar1.value.hour)
                @Assert(varchar1Got.value.minute == varchar1.value.minute)
                @Assert(varchar1Got.value.second == varchar1.value.second)
                @Assert(varchar1Got.value.nanosecond == varchar1.value.nanosecond)
                @Assert(varchar1Got.value.zoneId == varchar1.value.zoneId)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.year == clob1.value.year)
                @Assert(clob1Got.value.month == clob1.value.month)
                @Assert(clob1Got.value.dayOfMonth == clob1.value.dayOfMonth)
                @Assert(clob1Got.value.hour == clob1.value.hour)
                @Assert(clob1Got.value.minute == clob1.value.minute)
                @Assert(clob1Got.value.second == clob1.value.second)
                @Assert(clob1Got.value.nanosecond == clob1.value.nanosecond)
                @Assert(clob1Got.value.zoneId == clob1.value.zoneId)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = bytesToDateTime(blob1.value)
                @Assert(blob1Got.value.year == datetimetmp.year)
                @Assert(blob1Got.value.month == datetimetmp.month)
                @Assert(blob1Got.value.dayOfMonth == datetimetmp.dayOfMonth)
                @Assert(blob1Got.value.hour == datetimetmp.hour)
                @Assert(blob1Got.value.minute == datetimetmp.minute)
                @Assert(blob1Got.value.second == datetimetmp.second)
                @Assert(blob1Got.value.nanosecond == datetimetmp.nanosecond)
                @Assert(blob1Got.value.zoneId == datetimetmp.zoneId)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                println("${time1Got.value.nanosecond} == ${time1.value.nanosecond}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                @Assert(time1Got.value.nanosecond == time1.value.nanosecond)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.nanosecond == timetz1.value.nanosecond)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                println("${timestamp1Got.value.nanosecond} == ${timestamp1.value.nanosecond}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                @Assert(timestamp1Got.value.nanosecond == timestamp1.value.nanosecond)
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableTimestamp(): Unit {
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
            var char1 = SqlNullableTimestamp(DateTime.parse("2012-10-01 09:18:23 +01", "yyyy-MM-dd HH:mm:ss O"))
            var varchar1 = SqlNullableTimestamp(DateTime.parse("2013-01-12 19:28:33.312 +02", "yyyy-MM-dd HH:mm:ss.S O")
            )
            var clob1 = SqlNullableTimestamp(
                DateTime.parse("2020-11-12 21:58:53.651712 +03", "yyyy-MM-dd HH:mm:ss.SS O"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("2020-11-15 21:11:41.31242+04".toArray())
            // SqlNullableTimestamp与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
            var date1 = SqlNullableTimestamp(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 126456 +05", "yyyy-MM-dd HH:mm:ss SS O")
            var time1 = SqlNullableTimestamp(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223466 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlNullableTimestamp(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlNullableTimestamp(timestamp1tmp)
            // SqlNullableTimestamp与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 28237)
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
            var char1Got = SqlNullableTimestamp(DateTime.now())
            var varchar1Got = SqlNullableTimestamp(DateTime.now())
            var clob1Got = SqlNullableTimestamp(DateTime.now())
            var blob1Got = SqlNullableTimestamp(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlNullableTimestamp(DateTime.now())
            var timetz1Got = SqlNullableTimestamp(DateTime.now())
            var timestamp1Got = SqlNullableTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(getDateTime(char1Got.value).year == getDateTime(char1.value).year)
                @Assert(getDateTime(char1Got.value).month == getDateTime(char1.value).month)
                @Assert(getDateTime(char1Got.value).dayOfMonth == getDateTime(char1.value).dayOfMonth)
                @Assert(getDateTime(char1Got.value).hour == getDateTime(char1.value).hour)
                @Assert(getDateTime(char1Got.value).minute == getDateTime(char1.value).minute)
                @Assert(getDateTime(char1Got.value).second == getDateTime(char1.value).second)
                @Assert(getDateTime(char1Got.value).nanosecond == getDateTime(char1.value).nanosecond)
                @Assert(getDateTime(char1Got.value).zoneId == getDateTime(char1.value).zoneId)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(getDateTime(varchar1Got.value).year == getDateTime(varchar1.value).year)
                @Assert(getDateTime(varchar1Got.value).month == getDateTime(varchar1.value).month)
                @Assert(getDateTime(varchar1Got.value).dayOfMonth == getDateTime(varchar1.value).dayOfMonth)
                @Assert(getDateTime(varchar1Got.value).hour == getDateTime(varchar1.value).hour)
                @Assert(getDateTime(varchar1Got.value).minute == getDateTime(varchar1.value).minute)
                @Assert(getDateTime(varchar1Got.value).second == getDateTime(varchar1.value).second)
                @Assert(getDateTime(varchar1Got.value).nanosecond == getDateTime(varchar1.value).nanosecond)
                @Assert(getDateTime(varchar1Got.value).zoneId == getDateTime(varchar1.value).zoneId)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(getDateTime(clob1Got.value).year == getDateTime(clob1.value).year)
                @Assert(getDateTime(clob1Got.value).month == getDateTime(clob1.value).month)
                @Assert(getDateTime(clob1Got.value).dayOfMonth == getDateTime(clob1.value).dayOfMonth)
                @Assert(getDateTime(clob1Got.value).hour == getDateTime(clob1.value).hour)
                @Assert(getDateTime(clob1Got.value).minute == getDateTime(clob1.value).minute)
                @Assert(getDateTime(clob1Got.value).second == getDateTime(clob1.value).second)
                @Assert(getDateTime(clob1Got.value).nanosecond == getDateTime(clob1.value).nanosecond)
                @Assert(getDateTime(clob1Got.value).zoneId == getDateTime(clob1.value).zoneId)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = bytesToDateTime(blob1.value)
                @Assert(getDateTime(blob1Got.value).year == datetimetmp.year)
                @Assert(getDateTime(blob1Got.value).month == datetimetmp.month)
                @Assert(getDateTime(blob1Got.value).dayOfMonth == datetimetmp.dayOfMonth)
                @Assert(getDateTime(blob1Got.value).hour == datetimetmp.hour)
                @Assert(getDateTime(blob1Got.value).minute == datetimetmp.minute)
                @Assert(getDateTime(blob1Got.value).second == datetimetmp.second)
                @Assert(getDateTime(blob1Got.value).nanosecond == datetimetmp.nanosecond)
                @Assert(getDateTime(blob1Got.value).zoneId == datetimetmp.zoneId)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(getDateTime(date1Got.value).year == getDateTime(date1.value).year)
                @Assert(getDateTime(date1Got.value).month == getDateTime(date1.value).month)
                @Assert(getDateTime(date1Got.value).dayOfMonth == getDateTime(date1.value).dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                println("${getDateTime(time1Got.value).nanosecond} == ${getDateTime(time1.value).nanosecond}");
                @Assert(getDateTime(time1Got.value).hour == getDateTime(time1.value).hour)
                @Assert(getDateTime(time1Got.value).minute == getDateTime(time1.value).minute)
                @Assert(getDateTime(time1Got.value).second == getDateTime(time1.value).second)
                @Assert(getDateTime(time1Got.value).nanosecond == getDateTime(time1.value).nanosecond)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(getDateTime(timetz1Got.value).hour == getDateTime(timetz1.value).hour)
                @Assert(getDateTime(timetz1Got.value).minute == getDateTime(timetz1.value).minute)
                @Assert(getDateTime(timetz1Got.value).second == getDateTime(timetz1.value).second)
                @Assert(getDateTime(timetz1Got.value).nanosecond == getDateTime(timetz1.value).nanosecond)
                @Assert(getDateTime(timetz1Got.value).zoneId == getDateTime(timetz1.value).zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                println("${getDateTime(timestamp1Got.value).nanosecond} == ${getDateTime(timestamp1.value).nanosecond}");
                @Assert(getDateTime(timestamp1Got.value).toString() == getDateTime(timestamp1.value).toString())
                @Assert(getDateTime(timestamp1Got.value).nanosecond == getDateTime(timestamp1.value).nanosecond)
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlInterval(): Unit {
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
            var char1 = SqlInterval(time.Duration.second * 100)
            var varchar1 = SqlInterval(time.Duration.minute * 100)
            var clob1 = SqlInterval(time.Duration.hour * 100)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("P10-10-10T10:10:10".toArray())
            // SqlInterval与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            // SqlInterval与SqlDateTime转换无意义
            var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 126456 +05", "yyyy-MM-dd HH:mm:ss SS O")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223466 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 229237)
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
            var char1Got = SqlInterval(time.Duration.second)
            var varchar1Got = SqlInterval(time.Duration.second)
            var clob1Got = SqlInterval(time.Duration.second)
            var blob1Got = SqlInterval(time.Duration.second)
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlInterval(Duration.second)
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
                println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
                @Assert(char1Got.value == char1.value)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value == varchar1.value)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value == clob1.value)
                println("${blob1Got.value.toString()} == ${parseDurationStr2(bytesToString(blob1.value))}");
                @Assert(blob1Got.value.toString() == parseDurationStr2(bytesToString(blob1.value)).toString())
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                println("${time1Got.value.nanosecond} == ${time1.value.nanosecond}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                @Assert(time1Got.value.nanosecond == time1.value.nanosecond)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.nanosecond == timetz1.value.nanosecond)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                println("${timestamp1Got.value.nanosecond} == ${timestamp1.value.nanosecond}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                @Assert(timestamp1Got.value.nanosecond == timestamp1.value.nanosecond)
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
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
    func testSqlNullableInterval(): Unit {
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
            var char1 = SqlNullableInterval(time.Duration.second * 10)
            var varchar1 = SqlNullableInterval(time.Duration.minute * 10)
            var clob1 = SqlNullableInterval(time.Duration.hour * 10)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("P5-5-5T5:5:5".toArray())
            // SqlNullableInterval与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            // SqlNullableInterval与SqlDateTime转换无意义
            var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 126456 +05", "yyyy-MM-dd HH:mm:ss SS O")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223466 +08", "yyyy-MM-dd HH:mm:ss SS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456", "yyyy-MM-dd HH:mm:ss SS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlNullableInterval(time.Duration.second * 99837)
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
            var char1Got = SqlNullableInterval(time.Duration.second)
            var varchar1Got = SqlNullableInterval(time.Duration.second)
            var clob1Got = SqlNullableInterval(time.Duration.second)
            var blob1Got = SqlNullableInterval(time.Duration.second)
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
            var interval1Got = SqlNullableInterval(Duration.second)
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
                println("${getDuration(char1Got.value).toString().trimAscii()} == ${getDuration(char1.value).toString().trimAscii()}");
                @Assert(getDuration(char1Got.value) == getDuration(char1.value))
                println("${getDuration(varchar1Got.value).toString()} == ${getDuration(varchar1.value).toString().trimAscii()}");
                @Assert(getDuration(varchar1Got.value) == getDuration(varchar1.value))
                println("${getDuration(clob1Got.value).toString()} == ${getDuration(clob1.value).toString().trimAscii()}");
                @Assert(getDuration(clob1Got.value) == getDuration(clob1.value))
                println("${getDuration(blob1Got.value).toString()} == ${parseDurationStr2(bytesToString(blob1.value))}");
                @Assert(getDuration(blob1Got.value).toString() == parseDurationStr2(bytesToString(blob1.value)).toString())
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                println("${time1Got.value.nanosecond} == ${time1.value.nanosecond}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                @Assert(time1Got.value.nanosecond == time1.value.nanosecond)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.nanosecond == timetz1.value.nanosecond)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                println("${timestamp1Got.value.nanosecond} == ${timestamp1.value.nanosecond}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                @Assert(timestamp1Got.value.nanosecond == timestamp1.value.nanosecond)
                println("${getDuration(interval1Got.value).toString()} == ${getDuration(interval1.value)}");
                @Assert(getDuration(interval1Got.value) == getDuration(interval1.value))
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
