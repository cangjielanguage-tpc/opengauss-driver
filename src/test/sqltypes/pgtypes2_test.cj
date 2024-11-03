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
public class TestTypes2 {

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
            real1bas.write(real1value.toBits().toBeBytes())
            var real1 = SqlBlob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(double1value.toBits().toBeBytes())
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
            real1bas.write(real1value.toBits().toBeBytes())
            var real1 = SqlNullableBlob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(double1value.toBits().toBeBytes())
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
