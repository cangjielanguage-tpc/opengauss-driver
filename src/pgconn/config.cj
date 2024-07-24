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

internal import std.collection.*
internal import std.time.*
import net.tls.{TlsClientConfig}

public struct Config <: ToString & Equatable<Config> {
    public var scheme = DBType.Postgres
    public var host = "127.0.0.1"
    public var port = 5432u16
    public var database = "postgres"
    public var user = "postgres"
    public var password = ""
    public var connTimeout: Option<Duration> = None
    public var tlsconfig: Option<TlsClientConfig> = None
    public var params = HashMap<String, String>()
    var binary_parameters = false

    public operator func ==(rhs: Config): Bool {
        match ((tlsconfig, rhs.tlsconfig)) {
            case (Some(lt), Some(rt)) => match ((lt.clientCertificate, rt.clientCertificate)) {
                case (Some(lca), Some(rca)) => if (lca[0] != rca[0]) {
                    return false
                }
                // refEq(lca[1], rca[1])
                case (None, None) => ()
                case _ => return false
            }
            case (None, None) => ()
            case _ => return false
        }
        return scheme == rhs.scheme && host == rhs.host && port == rhs.port && database == rhs.database && user == rhs.
            user && password == rhs.password && connTimeout == rhs.connTimeout && params == rhs.params
    }

    public operator func !=(rhs: Config): Bool {
        return !(this == rhs)
    }

    public func toString(): String {
        return "host='${host}', port='${port}', database='${database}', user='${user}', password='${password}', params='${params}'"
    }
}
