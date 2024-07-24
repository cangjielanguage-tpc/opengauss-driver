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
package opengauss.pgconn

import std.binary.*
import std.collection.*
import std.math.numeric.*
import opengauss.utils.*

struct PGType {
    static const PGbool: Int32 = 16
    static const PGbytea: Int32 = 17
    static const PGchar: Int32 = 18
    static const PGint2: Int32 = 21
    static const PGint4: Int32 = 23
    static const PGint8: Int32 = 20
    static const PGtext: Int32 = 25
    static const PGjson: Int32 = 114
    static const PGxml: Int32 = 142
    static const PGfloat4: Int32 = 700
    static const PGfloat8: Int32 = 701
    static const PGbpchar: Int32 = 1042
    static const PGvarchar: Int32 = 1043
    static const PGnvarchar2: Int32 = 3969
    static const PGdate: Int32 = 1082
    static const PGtime: Int32 = 1083
    static const PGtimestamp: Int32 = 1114
    static const PGtimestamptz: Int32 = 1184
    static const PGtimetz: Int32 = 1266
    static const PG_bool: Int32 = 1000
    static const PG_bytea: Int32 = 1001
    static const PG_char: Int32 = 1002
    static const PG_int2: Int32 = 1005
    static const PG_int4: Int32 = 1007
    static const PG_int8: Int32 = 1016
    static const PG_text: Int32 = 1009
    static const PG_json: Int32 = 199
    static const PG_xml: Int32 = 143
    static const PG_float4: Int32 = 1021
    static const PG_float8: Int32 = 1022
    static const PG_varchar: Int32 = 1015
    static const PG_date: Int32 = 1182
    static const PG_time: Int32 = 1183
    static const PG_timestamp: Int32 = 1115
    static const PG_timestamptz: Int32 = 1185
    static const PG_timetz: Int32 = 1270
    static const PG_numeric: Int32 = 1700
}

func PGbool(val: Array<Byte>, fmtCode: Int16): ToString {
    match (val[0]) {
        case b't' => true
        case b'f' => false
        case 1 => true
        case 0 => false
        case _ => throw SqlException("invalid oid 16 value: ${val}")
    }
}
func PGbytea(val: Array<Byte>, fmtCode: Int16): ToString {
    val
}
func PGchar(val: Array<Byte>, fmtCode: Int16): ToString {
    String.fromUtf8(val)
}
func PGint2(val: Array<Byte>, fmtCode: Int16): ToString {
    if (fmtCode == 0) {
        let istr = String.fromUtf8(val)
        Int16.parse(istr)
    } else {
        match (val.size) {
            case 1 => Int16(val[0])
            case 2 => Int16.readBigEndian(val)
            case _ => throw SqlException("invalid length( ${val.size}) for oid 21")
        }
    }
}
func PGint4(val: Array<Byte>, fmtCode: Int16): ToString {
    if (fmtCode == 0) {
        let istr = String.fromUtf8(val)
        Int32.parse(istr)
    } else {
        match (val.size) {
            case 1 => Int32(val[0])
            case 2 => Int32(Int16.readBigEndian(val))
            case 4 => Int32.readBigEndian(val)
            case _ => throw SqlException("invalid length(${val.size}) for oid 23")
        }
    }
}
func PGint8(val: Array<Byte>, fmtCode: Int16): ToString {
    if (fmtCode == 0) {
        let istr = String.fromUtf8(val)
        Int64.parse(istr)
    } else {
        match (val.size) {
            case 1 => Int64(val[0])
            case 2 => Int64(Int32(Int16.readBigEndian(val)))
            case 4 => Int64(Int32.readBigEndian(val))
            case 8 => Int64.readBigEndian(val)
            case _ => throw SqlException("invalid length(${val.size}) for oid 20")
        }
    }
}
func PGfloat4(val: Array<Byte>, fmtCode: Int16): ToString {
    if (fmtCode == 0) {
        let istr = String.fromUtf8(val)
        Float32.parse(istr)
    } else {
        Float32.fromBits(UInt32.readBigEndian(val))
    }
}
func PGfloat8(val: Array<Byte>, fmtCode: Int16): ToString {
    if (fmtCode == 0) {
        let istr = String.fromUtf8(val)
        Float64.parse(istr)
    } else {
        Float64.fromBits(UInt64.readBigEndian(val))
    }
}
func PGdate(val: Array<Byte>, fmtCode: Int16): ToString {}
func PGtime(val: Array<Byte>, fmtCode: Int16): ToString {}
func PGtimetz(val: Array<Byte>, fmtCode: Int16): ToString {}
func PGtimestamp(val: Array<Byte>, fmtCode: Int16): ToString {
    if (fmtCode == 1) {
        let microsecSinceY2K = Int64.readBigEndian(val)
        match {
            case microsecSinceY2K == infinityMicrosecondOffset => DateTime.fromUnixTimeStamp(Duration.Max)
            case microsecSinceY2K == negativeInfinityMicrosecondOffset =>
                DateTime.fromUnixTimeStamp(
                    Duration.Min
                )
            case _ =>
                DateTime.ofEpoch(
                    second: microsecFromUnixEpochToY2K / 1000000 + microsecSinceY2K / 1000000,
                    nanosecond: (microsecFromUnixEpochToY2K % 1000000 * 1000) + (microsecSinceY2K % 1000000 * 1000)
                )
        }
    } else {
        var dts = String.fromUtf8(val)
        var bc = false
        if (dts.endsWith(" BC")) {
            dts = dts[..dts.size - 3]
            bc = true
        }
        dts = formatTS(dts)
        var dt: DateTime
        for (dtfmt in pgTimestampFormats) {
            try {
                dt = DateTime.parse(dts, dtfmt)
                if (bc) {
                    let year = -dt.year + 1
                    dt = DateTime.of(year: year, month: dt.month, dayOfMonth: dt.dayOfMonth, hour: dt.hour,
                        minute: dt.minute, second: dt.second, nanosecond: dt.nanosecond, timeZone: dt.zone)
                }
                return dt
            } catch (e: Exception) {
                continue
            }
        }
        throw SqlException("cannot parse ${dts}")
    }
}
func PGtimestamptz(val: Array<Byte>, fmtCode: Int16): ToString {
    if (fmtCode == 1) {
        let microsecSinceY2K = Int64.readBigEndian(val)
        match {
            case microsecSinceY2K == infinityMicrosecondOffset => DateTime.fromUnixTimeStamp(Duration.Max)
            case microsecSinceY2K == negativeInfinityMicrosecondOffset =>
                DateTime.fromUnixTimeStamp(
                    Duration.Min
                )
            case _ =>
                DateTime.ofEpoch(
                    second: microsecFromUnixEpochToY2K / 1000000 + microsecSinceY2K / 1000000,
                    nanosecond: (microsecFromUnixEpochToY2K % 1000000 * 1000) + (microsecSinceY2K % 1000000 * 1000)
                )
        }
    } else {
        var dts = String.fromUtf8(val)
        var bc = false
        if (dts.endsWith(" BC")) {
            dts = dts[..dts.size - 3]
            bc = true
        }
        dts = formatTS(dts)
        var dt: DateTime
        for (dtfmt in pgTimestamptzFormats) {
            try {
                dt = DateTime.parse(dts, dtfmt)
                if (bc) {
                    let year = -dt.year + 1
                    dt = DateTime.of(year: year, month: dt.month, dayOfMonth: dt.dayOfMonth, hour: dt.hour,
                        minute: dt.minute, second: dt.second, nanosecond: dt.nanosecond, timeZone: dt.zone)
                }
                return dt
            } catch (e: Exception) {
                continue
            }
        }
        throw SqlException("cannot parse ${dts}")
    }
}
func PGNumeric(val: Array<Byte>, fmtCode: Int16): ToString {
    if (fmtCode == 0) {
        let istr = String.fromUtf8(val)
        Decimal(istr)
    } else {
        throw SqlException("current not supported")
    }
}

public func oid2typename(datatypeOid: Int32): String {
    match (datatypeOid) {
        case 16 => "SqlBool"
        case 17 => "SqlVarBinary"
        case 18 => "SqlChar"
        case 21 => "SqlSmallInt"
        case 23 => "SqlInteger"
        case 20 => "SqlBigInt"
        case 25 => "SqlVarchar"
        case 114 => "SqlVarchar"
        case 142 => "SqlVarchar"
        case 700 => "SqlReal"
        case 701 => "SqlDouble"
        case 1042 => "SqlChar"
        case 1043 => "SqlVarchar"
        case 1082 => "SqlDate"
        case 1083 => "SqlTime"
        case 1114 => "SqlTimestamp"
        case 1184 => "SqlTimestamp"
        case 1266 => "SqlTimeTz"
        case 1700 => "SqlDecimal"
        case 3969 => "SqlVarchar"
        case 1000 => "Array<SqlBool>"
        case 1001 => "Array<SqlVarBinary>"
        case 1002 => "Array<SqlChar>"
        case 1005 => "Array<SqlBigInt>"
        case 1007 => "Array<SqlSmallInt>"
        case 1016 => "Array<SqlInteger>"
        case 1009 => "Array<SqlVarchar>"
        case 199 => "Array<SqlVarchar>"
        case 143 => "Array<SqlVarchar>"
        case 1021 => "Array<SqlReal>"
        case 1022 => "Array<SqlDouble>"
        case 1015 => "Array<SqlVarchar>"
        case 1182 => "Array<SqlDate>"
        case 1183 => "Array<SqlTime>"
        case 1115 => "Array<SqlTimestamp>"
        case 1185 => "Array<SqlTimestamp>"
        case 1270 => "Array<SqlTimeTz>"
        case _ => throw SqlException("not supported oid ${datatypeOid}")
    }
}

public let PGTypeMap: Map<Int32, (Array<Byte>, Int16) -> ToString> = HashMap<Int32, (Array<Byte>, Int16) -> ToString>(
    [
        (PGType.PGbool, PGbool),
        (PGType.PGbytea, PGbytea),
        (PGType.PGchar, PGchar),
        (PGType.PGint2, PGint2),
        (PGType.PGint4, PGint4),
        (PGType.PGint8, PGint8),
        (PGType.PGtext, PGchar),
        (PGType.PGjson, PGchar),
        (PGType.PGbpchar, PGchar),
        (PGType.PGnvarchar2, PGchar),
        (PGType.PGxml, PGchar),
        (PGType.PGfloat4, PGfloat4),
        (PGType.PGfloat8, PGfloat8),
        (PGType.PGvarchar, PGchar),
        (PGType.PGdate, PGdate),
        (PGType.PGtime, PGtime),
        (PGType.PGtimestamp, PGtimestamp),
        (PGType.PGtimestamptz, PGtimestamptz),
        (PGType.PGtimetz, PGtimetz),
        (PGType.PG_numeric, PGNumeric)
    ]
)

public func getSqlArrayValue<T>(val: Array<Byte>, fmtCode: Int16): Array<?T> {
    let ah = ArrayHeader()
    var rp = ah.decode(val)
    let elementCount = cardinality(ah.dimensions)
    let elems = ArrayList<?T>()
    for (i in 0..elementCount) {
        let elemLen = Int64(Int32.readBigEndian(val[rp..]))
        rp += 4
        if (elemLen >= 0) {
            match (PGTypeMap.get(ah.elementOID)) {
                case Some(fromFunc) =>
                    let elem = fromFunc(val[rp..rp + elemLen], fmtCode)
                    match (elem) {
                        case v: T => elems.append(v)
                        case _ => throw SqlException("can not convert ${ah.elementOID} value[${elem}] to T")
                    }
                case None => throw SqlException("not supported oid ${ah.elementOID}")
            }
            rp += elemLen
        } else {
            elems.append(None)
        }
    }
    return elems.toArray()
}
