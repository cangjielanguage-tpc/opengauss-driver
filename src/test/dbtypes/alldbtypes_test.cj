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

package test.dbtypes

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
public class TestAllDbTypes {
    @TestCase
    func testDbTypes(): Unit {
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
            var sql = "insert into typetest2(tinyint1, smallint1, integer1, binteger1, bigint1, numeric1, decimal1, number1, smallserial1, serial1, bigserial1, largeserial1, real1, float41, double1, float81, float7, dec1, interger1, boolean1, char1, character1, nchar1, varchar1, characterv1, varchar21, nvarchar21, text1, clob1, blob1, raw1, bytea1, date1, time1, time2, timestamp1, timestamp2, smalldatetime1, interval1, interval2, interval3, interval4, interval5, interval6, interval7, interval8, interval9, interval10, interval11, interval12, reltime1, abstime1, point1, lseg1, box1, path1, path2, polygon1, circle1, cidr1, inet1, macaddr1, bit1, bitv1, tsvector1, tsquery1, uuid1, json1, jsonb1, hll1, int4range1, int8range1, numrange1, tsrange1, tstzrange1, daterange1, money1, xml1, hash161, hash321) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var tinyint1 = SqlByte(10i8)
            var smallint1 = SqlSmallInt(100i16)
            var integer1 = SqlInteger(1000i32)
            var binteger1 = SqlBigInt(10000i64)
            var bigint1 = SqlBigInt(100000i64)
            var numeric1 = SqlDouble(1000000.101f64)
            var decimal1 = SqlDouble(2000000.202f64)
            var number1 = SqlDouble(3000000.303f64)
            var smallserial1 = SqlInteger(99i32)
            var serial1 = SqlInteger(999i32)
            var bigserial1 = SqlInteger(9999i32)
            var largeserial1 = SqlInteger(99999i32)
            var real1 = SqlReal(999.11f32)
            var float41 = SqlReal(988.22f32)
            var double1 = SqlDouble(3000002.303f64)
            var float81 = SqlDouble(5000005.505f64)
            var float7 = SqlDouble(8006.62f64)
            var dec1 = SqlDouble(9009009.912f64)
            var interger1 = SqlInteger(986781i32)
            var boolean1 = SqlBool(true)
            var char1 = SqlChar("char1")
            var character1 = SqlChar("character1")
            var nchar1 = SqlChar("nchar1")
            var varchar1 = SqlVarchar("varchar1")
            var characterv1 = SqlVarchar("characterv1")
            var varchar21 = SqlVarchar("varchar21")
            var nvarchar21 = SqlVarchar("nvarchar21")
            var text1 = SqlVarchar("text1")
            var clob1 = SqlVarchar("clob1")
            var blob1 = SqlBinary("blob1".toArray())
            var raw1 = SqlBinary("raw1".toArray())
            var bytea1 = SqlBinary("bytea1".toArray())
            var date1 = SqlDate(DateTime.parse("2023-12-19", "yyyy-MM-dd"))
            var time1 = SqlTime(DateTime.parse("2022-11-21 21:11:21 323456", "yyyy-MM-dd HH:mm:ss SS"))
            var time2 = SqlTime(DateTime.parse("2022-11-21 22:21:31 623", "yyyy-MM-dd HH:mm:ss S"))
            var timestamp1 = SqlTimestamp(DateTime.parse("2023-01-01 23:29:51 723", "yyyy-MM-dd HH:mm:ss S"))
            var timestamp2 = SqlTimestamp(DateTime.parse("2024-04-01 13:29:51 833+08", "yyyy-MM-dd HH:mm:ss SO"))
            var smalldatetime1 = SqlTimestamp(DateTime.parse("2024-08-21 23:48:53 901356", "yyyy-MM-dd HH:mm:ss SS"))
            var interval1 = SqlVarchar("1 day")
            var interval2 = SqlVarchar("1 year")
            var interval3 = SqlVarchar("1 mon")
            var interval4 = SqlVarchar("1 day")
            var interval5 = SqlVarchar("00:01:00")
            var interval6 = SqlVarchar("1 day")
            var interval7 = SqlVarchar("1 day")
            var interval8 = SqlVarchar("01:00:00")
            var interval9 = SqlVarchar("00:00:01")
            var interval10 = SqlVarchar("1 day")
            var interval11 = SqlVarchar("01:00:00")
            var interval12 = SqlVarchar("00:01:00")
            var reltime1 = SqlVarchar("1 day")
            var abstime1 = SqlVarchar("2024-09-12 13:28:23+08")
            var point1 = SqlVarchar("(1, 2)")
            var lseg1 = SqlVarchar("((10, 20), (3, 4))")
            var box1 = SqlVarchar("((20, 30), (40, 50))")
            var path1 = SqlVarchar("((200, 300), (400, 500), (100, 100), (100, 200), (10, 20))")
            var path2 = SqlVarchar("[(30, 20), (40, 60), (10, 100), (100, 20), (10, 20)]")
            var polygon1 = SqlVarchar("((200, 30), (400, 50), (100, 10), (10, 200), (10, 20))")
            var circle1 = SqlVarchar("<(21, 35),8>")
            var cidr1 = SqlVarchar("192.168.2")
            var inet1 = SqlVarchar("192.168.2.10")
            var macaddr1 = SqlVarchar("0A:AB:CD:A1:1E:23")
            var bit1 = SqlVarchar("101")
            var bitv1 = SqlVarchar("10101")
            var tsvector1 = SqlVarchar("tsvector1")
            var tsquery1 = SqlVarchar("tsquery1")
            var uuid1 = SqlVarchar("A0EEBC99-9C0B-4EF8-BB6D-6BB9BD380A11")
            var json1 = SqlVarchar("{\"json1\": \"1\"}")
            var jsonb1 = SqlVarchar("{\"jsonb1\": \"2\"}")
            var hll1 = SqlVarchar("\\x484c4c00000000002b05000000000000000000000000000000000000")
            var int4range1 = SqlVarchar("(1, 3)")
            var int8range1 = SqlVarchar("(10, 30)")
            var numrange1 = SqlVarchar("(100, 300)")
            var tsrange1 = SqlVarchar("(2020-01-01 10:00:00, 2020-02-01 11:00:00)")
            var tstzrange1 = SqlVarchar("(2020-01-01 11:00:00, 2020-03-01 12:00:00)")
            var daterange1 = SqlVarchar("(2020-01-01, 2023-09-09)")
            var money1 = SqlVarchar("100")
            var xml1 = SqlVarchar("<xml1>xcontent</xml1>")
            var hash161 = SqlVarchar("9009890")
            var hash321 = SqlVarchar("87910131879101318791013187910131")
            var updateresult = statement.update(
                tinyint1,
                smallint1,
                integer1,
                binteger1,
                bigint1,
                numeric1,
                decimal1,
                number1,
                smallserial1,
                serial1,
                bigserial1,
                largeserial1,
                real1,
                float41,
                double1,
                float81,
                float7,
                dec1,
                interger1,
                boolean1,
                char1,
                character1,
                nchar1,
                varchar1,
                characterv1,
                varchar21,
                nvarchar21,
                text1,
                clob1,
                blob1,
                raw1,
                bytea1,
                date1,
                time1,
                time2,
                timestamp1,
                timestamp2,
                smalldatetime1,
                interval1,
                interval2,
                interval3,
                interval4,
                interval5,
                interval6,
                interval7,
                interval8,
                interval9,
                interval10,
                interval11,
                interval12,
                reltime1,
                abstime1,
                point1,
                lseg1,
                box1,
                path1,
                path2,
                polygon1,
                circle1,
                cidr1,
                inet1,
                macaddr1,
                bit1,
                bitv1,
                tsvector1,
                tsquery1,
                uuid1,
                json1,
                jsonb1,
                hll1,
                int4range1,
                int8range1,
                numrange1,
                tsrange1,
                tstzrange1,
                daterange1,
                money1,
                xml1,
                hash161,
                hash321
            )
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select tinyint1, smallint1, integer1, binteger1, bigint1, numeric1, decimal1, number1, smallserial1, serial1, bigserial1, largeserial1, real1, float41, double1, float81, float7, dec1, interger1, boolean1, char1, character1, nchar1, varchar1, characterv1, varchar21, nvarchar21, text1, clob1, blob1, raw1, bytea1, date1, time1, time2, timestamp1, timestamp2, smalldatetime1, interval1, interval2, interval3, interval4, interval5, interval6, interval7, interval8, interval9, interval10, interval11, interval12, reltime1, abstime1, point1, lseg1, box1, path1, path2, polygon1, circle1, cidr1, inet1, macaddr1, bit1, bitv1, tsvector1, tsquery1, uuid1, json1, jsonb1, hll1, int4range1, int8range1, numrange1, tsrange1, tstzrange1, daterange1, money1, xml1, hash161, hash321 from typetest2 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            println("statement.parameterColumnInfos.size = ${statement.parameterColumnInfos.size}")
            var tinyint1Got = SqlByte(0i8)
            var smallint1Got = SqlSmallInt(0i16)
            var integer1Got = SqlInteger(0i32)
            var binteger1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var numeric1Got = SqlDouble(0.0f64)
            var decimal1Got = SqlDouble(0.0f64)
            var number1Got = SqlDouble(0.0f64)
            var smallserial1Got = SqlInteger(0i32)
            var serial1Got = SqlInteger(0i32)
            var bigserial1Got = SqlInteger(0i32)
            var largeserial1Got = SqlInteger(0i32)
            var real1Got = SqlReal(0.0f32)
            var float41Got = SqlReal(0.0f32)
            var double1Got = SqlDouble(0.0f64)
            var float81Got = SqlDouble(0.0f64)
            var float7Got = SqlDouble(0.0f64)
            var dec1Got = SqlDouble(0.0f64)
            var interger1Got = SqlDouble(0.0f64)
            var boolean1Got = SqlBool(false)
            var char1Got = SqlChar("")
            var character1Got = SqlChar("")
            var nchar1Got = SqlChar("")
            var varchar1Got = SqlVarchar("")
            var characterv1Got = SqlVarchar("")
            var varchar21Got = SqlVarchar("")
            var nvarchar21Got = SqlVarchar("")
            var text1Got = SqlVarchar("")
            var clob1Got = SqlVarchar("")
            var blob1Got = SqlBinary("".toArray())
            var raw1Got = SqlBinary("".toArray())
            var bytea1Got = SqlBinary("".toArray())
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.UnixEpoch)
            var time2Got = SqlTime(DateTime.UnixEpoch)
            var timestamp1Got = SqlTimestamp(DateTime.UnixEpoch)
            var timestamp2Got = SqlTimestamp(DateTime.UnixEpoch)
            var smalldatetime1Got = SqlTimestamp(DateTime.UnixEpoch)
            var interval1Got = SqlInterval(Duration.second)
            var interval2Got = SqlInterval(Duration.second)
            var interval3Got = SqlInterval(Duration.second)
            var interval4Got = SqlInterval(Duration.second)
            var interval5Got = SqlInterval(Duration.second)
            var interval6Got = SqlInterval(Duration.second)
            var interval7Got = SqlInterval(Duration.second)
            var interval8Got = SqlInterval(Duration.second)
            var interval9Got = SqlInterval(Duration.second)
            var interval10Got = SqlInterval(Duration.second)
            var interval11Got = SqlInterval(Duration.second)
            var interval12Got = SqlInterval(Duration.second)
            var reltime1Got = SqlInterval(Duration.second)
            var abstime1Got = SqlTimestamp(DateTime.now())
            var point1Got = SqlVarchar("")
            var lseg1Got = SqlVarchar("")
            var box1Got = SqlVarchar("")
            var path1Got = SqlVarchar("")
            var path2Got = SqlVarchar("")
            var polygon1Got = SqlVarchar("")
            var circle1Got = SqlVarchar("")
            var cidr1Got = SqlVarchar("")
            var inet1Got = SqlVarchar("")
            var macaddr1Got = SqlVarchar("")
            var bit1Got = SqlVarchar("")
            var bitv1Got = SqlVarchar("")
            var tsvector1Got = SqlVarchar("")
            var tsquery1Got = SqlVarchar("")
            var uuid1Got = SqlVarchar("")
            var json1Got = SqlVarchar("")
            var jsonb1Got = SqlVarchar("")
            var hll1Got = SqlVarchar("")
            var int4range1Got = SqlVarchar("")
            var int8range1Got = SqlVarchar("")
            var numrange1Got = SqlVarchar("")
            var tsrange1Got = SqlVarchar("")
            var tstzrange1Got = SqlVarchar("")
            var daterange1Got = SqlVarchar("")
            var money1Got = SqlVarchar("")
            var xml1Got = SqlVarchar("")
            var hash161Got = SqlVarchar("")
            var hash321Got = SqlVarchar("")
            let queryResult = statement.query(varchar1)
            let rowsOption = queryResult as Rows
            // match (rowsOption) {
            //     case Some(rows) =>
            //         println("name, typeName, displaySize, length, scale, nullable")
            //         for (columnInfo in rows.columnInfos) {
            //             println(
            //                 "${columnInfo.name}, ${columnInfo.typeName}, ${columnInfo.displaySize}, ${columnInfo.length}, ${columnInfo.scale}, ${columnInfo.nullable}"
            //             )
            //         }
            //     case _ => ()
            // }
            var count = 0
            while (queryResult.next(
                    tinyint1Got,
                    smallint1Got,
                    integer1Got,
                    binteger1Got,
                    bigint1Got,
                    numeric1Got,
                    decimal1Got,
                    number1Got,
                    smallserial1Got,
                    serial1Got,
                    bigserial1Got,
                    largeserial1Got,
                    real1Got,
                    float41Got,
                    double1Got,
                    float81Got,
                    float7Got,
                    dec1Got,
                    interger1Got,
                    boolean1Got,
                    char1Got,
                    character1Got,
                    nchar1Got,
                    varchar1Got,
                    characterv1Got,
                    varchar21Got,
                    nvarchar21Got,
                    text1Got,
                    clob1Got,
                    blob1Got,
                    raw1Got,
                    bytea1Got,
                    date1Got,
                    time1Got,
                    time2Got,
                    timestamp1Got,
                    timestamp2Got,
                    smalldatetime1Got,
                    interval1Got,
                    interval2Got,
                    interval3Got,
                    interval4Got,
                    interval5Got,
                    interval6Got,
                    interval7Got,
                    interval8Got,
                    interval9Got,
                    interval10Got,
                    interval11Got,
                    interval12Got,
                    reltime1Got,
                    abstime1Got,
                    point1Got,
                    lseg1Got,
                    box1Got,
                    path1Got,
                    path2Got,
                    polygon1Got,
                    circle1Got,
                    cidr1Got,
                    inet1Got,
                    macaddr1Got,
                    bit1Got,
                    bitv1Got,
                    tsvector1Got,
                    tsquery1Got,
                    uuid1Got,
                    json1Got,
                    jsonb1Got,
                    hll1Got,
                    int4range1Got,
                    int8range1Got,
                    numrange1Got,
                    tsrange1Got,
                    tstzrange1Got,
                    daterange1Got,
                    money1Got,
                    xml1Got,
                    hash161Got,
                    hash321Got
                )) {
                println("${tinyint1Got.value} == ${tinyint1.value}")
                @Assert(tinyint1Got.value == tinyint1.value)
                println("${smallint1Got.value} == ${smallint1.value}")
                @Assert(smallint1Got.value == smallint1.value)
                println("${integer1Got.value} == ${integer1.value}")
                @Assert(integer1Got.value == integer1.value)
                println("${binteger1Got.value} == ${binteger1.value}")
                @Assert(binteger1Got.value == binteger1.value)
                println("${bigint1Got.value} == ${bigint1.value}")
                @Assert(bigint1Got.value == bigint1.value)
                println("${numeric1Got.value} == ${numeric1.value}")
                @Assert(doubleEquals(Float64(numeric1Got.value), Float64(numeric1.value)))
                println("${decimal1Got.value} == ${decimal1.value}")
                @Assert(doubleEquals(Float64(decimal1Got.value), Float64(decimal1.value)))
                println("${number1Got.value} == ${number1.value}")
                @Assert(doubleEquals(Float64(number1Got.value), Float64(number1.value)))
                println("${smallserial1Got.value} == ${smallserial1.value}")
                @Assert(smallserial1Got.value == smallserial1.value)
                println("${serial1Got.value} == ${serial1.value}")
                @Assert(serial1Got.value == serial1.value)
                println("${bigserial1Got.value} == ${bigserial1.value}")
                @Assert(bigserial1Got.value == bigserial1.value)
                println("${largeserial1Got.value} == ${largeserial1.value}")
                @Assert(largeserial1Got.value == largeserial1.value)
                println("${real1Got.value} == ${real1.value}")
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${float41Got.value} == ${float41.value}")
                @Assert(doubleEquals(Float64(float41Got.value), Float64(float41.value)))
                println("${double1Got.value} == ${double1.value}")
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${float81Got.value} == ${float81.value}")
                @Assert(doubleEquals(Float64(float81Got.value), Float64(float81.value)))
                println("${float7Got.value} == ${float7.value}")
                @Assert(doubleEquals(Float64(float7Got.value), Float64(float7.value)))
                println("${dec1Got.value} == ${dec1.value}")
                @Assert(doubleEquals(Float64(dec1Got.value), Float64(dec1.value)))
                println("${interger1Got.value} == ${interger1.value}")
                @Assert(doubleEquals(Float64(interger1Got.value), Float64(interger1.value)))
                println("${boolean1Got.value} == ${boolean1.value}")
                @Assert(boolean1Got.value == boolean1.value)
                println("${char1Got.value} == ${char1.value}")
                @Assert(char1Got.value.trimAscii() == char1.value.trimAscii())
                println("${character1Got.value} == ${character1.value}")
                @Assert(character1Got.value.trimAscii() == character1.value.trimAscii())
                println("${nchar1Got.value} == ${nchar1.value}")
                @Assert(nchar1Got.value.trimAscii() == nchar1.value.trimAscii())
                println("${varchar1Got.value} == ${varchar1.value}")
                @Assert(varchar1Got.value.trimAscii() == varchar1.value.trimAscii())
                println("${characterv1Got.value} == ${characterv1.value}")
                @Assert(characterv1Got.value.trimAscii() == characterv1.value.trimAscii())
                println("${varchar21Got.value} == ${varchar21.value}")
                @Assert(varchar21Got.value.trimAscii() == varchar21.value.trimAscii())
                println("${nvarchar21Got.value} == ${nvarchar21.value}")
                @Assert(nvarchar21Got.value.trimAscii() == nvarchar21.value.trimAscii())
                println("${text1Got.value} == ${text1.value}")
                @Assert(text1Got.value.trimAscii() == text1.value.trimAscii())
                println("${clob1Got.value} == ${clob1.value}")
                @Assert(clob1Got.value.trimAscii() == clob1.value.trimAscii())
                println("${blob1Got.value} == ${blob1.value}")
                @Assert(blob1Got.value.toString() == blob1.value.toString())
                println("${raw1Got.value} == ${raw1.value}")
                @Assert(raw1Got.value.toString() == raw1.value.toString())
                println("${bytea1Got.value} == ${bytea1.value}")
                @Assert(bytea1Got.value.toString() == bytea1.value.toString())
                println("${date1Got.value} == ${date1.value}")
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value} == ${time1.value}")
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${time2Got.value} == ${time2.value}")
                @Assert(time2Got.value.hour == time2.value.hour)
                @Assert(time2Got.value.minute == time2.value.minute)
                @Assert(time2Got.value.second == time2.value.second)
                println("${timestamp1Got.value} == ${timestamp1.value}")
                @Assert(timestamp1Got.value.toString("yyyy-MM-dd HH:mm:ss.SS") == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SS"))
                println("${timestamp2Got.value} == ${timestamp2.value}")
                @Assert(timestamp2Got.value.toString() == timestamp2.value.toString())
                println("${smalldatetime1Got.value} == ${smalldatetime1.value}")
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                @Assert(time1Got.value.hour == time1.value.hour)
                println("${interval1Got.value} == ${interval1.value}")
                @Assert(interval1Got.value.toString() == "1d")
                println("${interval2Got.value} == ${interval2.value}")
                @Assert(interval2Got.value.toString() == "365d")
                println("${interval3Got.value} == ${interval3.value}")
                @Assert(interval3Got.value.toString() == "30d")
                println("${interval4Got.value} == ${interval4.value}")
                @Assert(interval4Got.value.toString() == "1d")
                println("${interval5Got.value} == ${interval5.value}")
                @Assert(interval5Got.value.toString() == "1m")
                println("${interval6Got.value} == ${interval6.value}")
                @Assert(interval6Got.value.toString() == "1d")
                println("${interval7Got.value} == ${interval7.value}")
                @Assert(interval7Got.value.toString() == "1d")
                println("${interval8Got.value} == ${interval8.value}")
                @Assert(interval8Got.value.toString() == "1h")
                println("${interval9Got.value} == ${interval9.value}")
                @Assert(interval9Got.value.toString() == "1s")
                println("${interval10Got.value} == ${interval10.value}")
                @Assert(interval10Got.value.toString() == "1d")
                println("${interval11Got.value} == ${interval11.value}")
                @Assert(interval11Got.value.toString() == "1h")
                println("${interval12Got.value} == ${interval12.value}")
                @Assert(interval12Got.value.toString() == "1m")
                println("${reltime1Got.value} == ${reltime1.value}")
                @Assert(reltime1Got.value.toString() == "1d")
                println("${abstime1Got.value} == ${abstime1.value}")
                var datetimetmp = DateTime.parse(abstime1.value, "yyyy-MM-dd HH:mm:ssO")
                @Assert(abstime1Got.value.year == datetimetmp.year)
                @Assert(abstime1Got.value.month == datetimetmp.month)
                @Assert(abstime1Got.value.dayOfMonth == datetimetmp.dayOfMonth)
                @Assert(abstime1Got.value.hour == datetimetmp.hour)
                @Assert(abstime1Got.value.minute == datetimetmp.minute)
                @Assert(abstime1Got.value.second == datetimetmp.second)
                @Assert(abstime1Got.value.zoneId == datetimetmp.zoneId)
                println("${point1Got.value} == ${point1.value}")
                @Assert(point1Got.value == "(1,2)")
                println("${lseg1Got.value} == ${lseg1.value}")
                @Assert(lseg1Got.value == "[(10,20),(3,4)]")
                println("${box1Got.value} == ${box1.value}")
                @Assert(box1Got.value == "(40,50),(20,30)")
                println("${path1Got.value} == ${path1.value}")
                @Assert(path1Got.value == "((200,300),(400,500),(100,100),(100,200),(10,20))")
                println("${path2Got.value} == ${path2.value}")
                @Assert(path2Got.value == "[(30,20),(40,60),(10,100),(100,20),(10,20)]")
                println("${polygon1Got.value} == ${polygon1.value}")
                @Assert(polygon1Got.value == "((200,30),(400,50),(100,10),(10,200),(10,20))")
                println("${circle1Got.value} == ${circle1.value}")
                @Assert(circle1Got.value == "<(21,35),8>")
                println("${cidr1Got.value} == ${cidr1.value}")
                @Assert(cidr1Got.value == "192.168.2.0/24")
                println("${inet1Got.value} == ${inet1.value}")
                @Assert(inet1Got.value == inet1.value)
                println("${macaddr1Got.value} == ${macaddr1.value}")
                @Assert(macaddr1Got.value == "0a:ab:cd:a1:1e:23")
                println("${bit1Got.value} == ${bit1.value}")
                @Assert(bit1Got.value == bit1.value)
                println("${bitv1Got.value} == ${bitv1.value}")
                @Assert(bitv1Got.value == bitv1.value)
                println("${tsvector1Got.value} == ${tsvector1.value}")
                @Assert(tsvector1Got.value == "'tsvector1'")
                println("${tsquery1Got.value} == ${tsquery1.value}")
                @Assert(tsquery1Got.value == "'tsquery1'")
                println("${uuid1Got.value} == ${uuid1.value}")
                @Assert(uuid1Got.value.toString() == "a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11")
                println("${json1Got.value} == ${json1.value}")
                @Assert(json1Got.value == json1.value)
                println("${jsonb1Got.value} == ${jsonb1.value}")
                @Assert(jsonb1Got.value == jsonb1.value)
                println("${hll1Got.value} == ${hll1.value}")
                @Assert(hll1Got.value == hll1.value)
                println("${int4range1Got.value} == ${int4range1.value}")
                @Assert(int4range1Got.value == "[2,3)")
                println("${int8range1Got.value} == ${int8range1.value}")
                @Assert(int8range1Got.value == "[11,30)")
                println("${numrange1Got.value} == ${numrange1.value}")
                @Assert(numrange1Got.value == "(100,300)")
                println("${tsrange1Got.value} == ${tsrange1.value}")
                @Assert(tsrange1Got.value == "(\"2020-01-01 10:00:00\",\"2020-02-01 11:00:00\")")
                println("${tstzrange1Got.value} == ${tstzrange1.value}")
                @Assert(tstzrange1Got.value == "(\"2020-01-01 11:00:00+08\",\"2020-03-01 12:00:00+08\")")
                println("${daterange1Got.value} == ${daterange1.value}")
                @Assert(daterange1Got.value == "[2020-01-02,2023-09-09)")
                println("${money1Got.value} == ${money1.value}")
                @Assert(money1Got.value == "$100.00")
                println("${xml1Got.value} == ${xml1.value}")
                @Assert(xml1Got.value == xml1.value)
                println("${hash161Got.value} == ${hash161.value}")
                @Assert(hash161Got.value == "0000000009009890")
                println("${hash321Got.value} == ${hash321.value}")
                @Assert(hash321Got.value == hash321.value)
                count++
            }
            @Assert(count > 0)

            statement.close()

            sql = "delete from typetest2 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.update(varchar1)
            statement.close()
            println("test finished and the test case is OK.")
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    func doubleEquals(double1: Float64, double2: Float64): Bool {
        return (double1 == double2) || ((double2 - 0.01 < double1) && (double1 < double2 + 0.01)) || ((double1 - 0.01 <
            double2) && (double2 < double1 + 0.01))
    }
}
