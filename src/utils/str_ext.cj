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
package opengauss.utils
import std.time.*
import std.collection.*

public interface StringExtention {
    func partition(c: Byte): (String, Byte, String)
    func rpartition(c: Byte): (String, Byte, String)
}

extend String <: StringExtention {
    public func partition(c: Byte): (String, Byte, String) {
        match (this.indexOf(c)) {
            case Some(i) => return (this[0..i], c, if (i < this.size - 1) {
                    this[i + 1..this.size]
                } else {
                    ""
                })
            case _ => return ("", c, "")
        }
    }
    public func rpartition(c: Byte): (String, Byte, String) {
        match (this.lastIndexOf(c)) {
            case Some(i) => return (this[0..i], c, if (i < this.size - 1) {
                    this[i + 1..this.size]
                } else {
                    ""
                })
            case _ => return ("", c, "")
        }
    }
}

public func formatTS(ts: String): String {
    var tmpts = ts
    match (ts.indexOf("-")) {
        case Some(v) => ()
        case _ => tmpts = DateTime.now().toString("yyyy-MM-dd") + " " + ts.trimAscii()
    }
    let tsit = tmpts.iterator()
    let sb = ArrayList<Byte>()
    let nanosb = ArrayList<Byte>()
    var state = 0
    while (true) {
        let c = tsit.next() ?? break
        match {
            case c == b'.' =>
                sb.append(c)
                state = 1
            case c >= b'0' && c <= b'9' => if (state == 1) {
                nanosb.append(c)
            } else {
                sb.append(c)
            }
            case _ =>
                if (state == 1) {
                    var nano = unsafe { String.fromUtf8Unchecked(nanosb.toArray()) }
                    nano = nano.padRight(6, padding: "0")
                    sb.appendAll(nano.toArray())
                    state = 0
                    nanosb.clear()
                }
                sb.append(c)
        }
    }
    if (nanosb.size > 0) {
        var nano = unsafe { String.fromUtf8Unchecked(nanosb.toArray()) }
        nano = nano.padRight(6, padding: "0")
        sb.appendAll(nano.toArray())
    }
    return unsafe { String.fromUtf8Unchecked(sb.toArray()) }
}

public func stringToBool(str: String): Bool {
    var lowerStr = str.toAsciiLower().trimAscii()
    match (lowerStr) {
        case "1" => return true
        case "true" => return true
        case _ => return false
    }
}

public func getFirstWord(str: String): String {
    var ret = ""
    var firstIndex = getFirstNotSpaceIndex(str, 0i64)
    if ((firstIndex >= str.size) || (firstIndex < 0))  {
        return ""
    }
    var endIndex = getFirstSpaceIndex(str, firstIndex)
    if (endIndex < 0) {
        ret = str[firstIndex..]
    } else {
        ret = str[firstIndex..endIndex]
    }
    return ret
}

public func getFirstNotSpaceIndex(str: String, startIndex: Int64): Int64 {
    var ret = startIndex
    if (ret >= str.size) {
        return -1
    }
    while ((str[ret] == b' ') || (str[ret] == b'\t') || (str[ret] == b'\n') || (str[ret] == b'\r')) {
        ret++
        if (ret >= str.size) {
            ret = -1
            break;
        }
    }
    return ret
}

public func getFirstSpaceIndex(str: String, startIndex: Int64): Int64 {
    var ret = startIndex
    if (ret >= str.size) {
        return -1
    }
    while ((str[ret] != b' ') && (str[ret] != b'\t') && (str[ret] != b'\n') && (str[ret] != b'\r')) {
        ret++
        if (ret >= str.size) {
            ret = -1
            break;
        }
    }
    return ret
}
