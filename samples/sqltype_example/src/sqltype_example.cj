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

from std import database.sql.*
from std import time.*
from std import io.*
from opengauss_driver import driver.*
from opengauss_driver import pgconn.{bytesToDateTime, stringToDateTime}
from opengauss_driver import utils.*

main(): Int64 {
    loadDefaultEnv()
    var url = getEnvString("connectionString")
    let drvopt = DriverManager.getDriver("opengauss")
    var drv: Driver
    match (drvopt) {
        case Some(v) => drv = v
        case None =>
            println("cannot get the opengauss driver")
            return 1
    }
    let ds = drv.open(url)
    try (conn = ds.connect()) {
        let metadata = conn.getMetaData()
        var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
        var statement = conn.prepareStatement(sql)
        var char1 = SqlChar("09:18:23")
        var varchar1 = SqlVarchar("19:28:33.312")
        var clob1value = "21:58:53.651712"
        var clob1bas = ByteArrayStream()
        clob1bas.write(clob1value.toArray())
        var clob1 = SqlClob(clob1bas)
        var blob1value = "22:31:41.31242"
        var blob1bas = ByteArrayStream()
        blob1bas.write(blob1value.toArray())
        var blob1 = SqlBlob(blob1bas)
        var boolean1 = SqlBool(true)
        var tinyint1 = SqlByte(113i8)
        var smallint1 = SqlSmallInt(-21i16)
        var integer1 = SqlInteger(-19897i32)
        var bigint1 = SqlBigInt(108917i64)
        var real1 = SqlReal(909.91f32)
        var double1 = SqlDouble(9571781818.9819f64)
        var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
        var date1 = SqlDate(date1tmp)
        var time1tmp = DateTime.parse("2018-03-09 10:11:51 123456389", "yyyy-MM-dd HH:mm:ss SSS")
        var time1 = SqlTime(time1tmp)
        var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
        var timetz1 = SqlTimeTz(time1tztmp)
        var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
        var timestamp1 = SqlTimestamp(timestamp1tmp)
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
        statement.close()

        sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
        statement = conn.prepareStatement(sql)
        var char1Got = SqlChar("")
        var varchar1Got = SqlVarchar("")
        var tmp = ByteArrayStream()
        var clob1Got = SqlClob(tmp)
        var blob1Got = SqlBlob(tmp)
        var boolean1Got = SqlBool(true)
        var tinyint1Got = SqlByte(0i8)
        var smallint1Got = SqlSmallInt(0i16)
        var integer1Got = SqlInteger(0i32)
        var bigint1Got = SqlBigInt(0i64)
        var real1Got = SqlDouble(0.0f64)
        var double1Got = SqlDouble(0.0f64)
        var date1Got = SqlDate(DateTime.now())
        var time1Got = SqlTime(DateTime.now())
        var timetz1Got = SqlTime(DateTime.now())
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
            println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
            println("${inputStreamToStringMax1024(clob1Got.value)} == ${clob1value}");
            println("${inputStreamToStringMax1024(blob1Got.value)} == ${blob1value}");
            println("${boolean1Got.value} == ${boolean1.value}");
            println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
            println("${smallint1Got.value.toString()} == ${smallint1.value}");
            println("${integer1Got.value} == ${integer1.value}");
            println("${bigint1Got.value} == ${bigint1.value}");
            println("${real1Got.value.toString()} == ${real1.value}");
            println("${double1Got.value.toString()} == ${double1.value}");
            println("${date1Got.value.toString()} == ${date1.value}");
            println("${time1Got.value.toString()} == ${time1.value}");
            println("${timetz1Got.value.toString()} == ${timetz1.value}");
            println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
            println("zoneId=${timestamp1Got.value.zoneId}")
            println("${interval1Got.value.toString()} == ${interval1.value}");
            count++
        }
        statement.close()

        sql = "delete from typetest1 where varchar1 = ?"
        statement = conn.prepareStatement(sql)
        statement.query(varchar1)
        statement.close()
    } catch (ex: Exception) {
        ex.printStackTrace()
    }

    return 0
}

func inputStreamToStringMax1024(inputStream: InputStream): String {
    var buf = Array<Byte>(1024, item: 0)
    var readlen = inputStream.read(buf)
    return bytesToString(buf, 0, readlen)
}
