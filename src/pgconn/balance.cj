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
package pgconn

public enum BalanceType {
    | LEASTCONN
    | ROUNDROBIN

    public static func of(v: Int32): BalanceType {
        match (v) {
            case 0 => LEASTCONN
            case 1 => ROUNDROBIN
            case _ => LEASTCONN
        }
    }

    public static func of(v: String): BalanceType {
        var lowerv = v.toAsciiLower()
        match (lowerv) {
            case "leastconn" => LEASTCONN
            case "roundrobin" => ROUNDROBIN
            case _ => LEASTCONN
        }
    }

    public func value(): Int32 {
        match (this) {
            case LEASTCONN => 0
            case ROUNDROBIN => 1
            case _ => 0
        }
    }
}
