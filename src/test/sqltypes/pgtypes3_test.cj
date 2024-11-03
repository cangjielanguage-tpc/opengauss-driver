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
public class TestTypes3 {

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
