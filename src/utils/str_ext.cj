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
    let tsit = ts.iterator()
    let sb = ArrayList<Byte>()
    let nanosb = ArrayList<Byte>()
    var state = 0
    while (true) {
        let c = tsit.next() ?? break
        match {
            case c == b'.' =>
                sb.append(c)
                state = 1
            case c >= b'0' || c <= b'9' => if (state == 1) {
                nanosb.append(c)
            } else {
                sb.append(c)
            }
            case _ =>
                if (state == 1) {
                    var nano = unsafe { String.fromUtf8Unchecked(nanosb.toArray()) }
                    nano = nano.padRight(3, padding: "0")
                    sb.appendAll(nano.toArray())
                    state = 0
                    nanosb.clear()
                }
                sb.append(c)
        }
    }
    if (nanosb.size > 0) {
        var nano = unsafe { String.fromUtf8Unchecked(nanosb.toArray()) }
        nano = nano.padRight(3, padding: "0")
        sb.appendAll(nano.toArray())
    }
    return unsafe { String.fromUtf8Unchecked(sb.toArray()) }
}
