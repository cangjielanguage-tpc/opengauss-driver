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

import slog.*

public struct ConnHolder {
    public var host = "127.0.0.1"
    public var port = 5432u16
    public var connCount = 0i32
}

public class ConnManager {
    var connMap = HashMap<String, ConnHolder>()
    let connMapLock = ReentrantReadWriteMutex()

    var connIndex = AtomicInt64(0)

    static let instLock = ReentrantMutex()
    static var inst: ?ConnManager = Option<ConnManager>.None

    public static func instance(): ConnManager {
        match(inst) {
            case Some(v) => return v
            case _ =>
                synchronized(instLock) {
                    match(inst) {
                        case Some(v) => return v
                        case _ => 
                            var ret = ConnManager()
                            inst = ret
                            return ret
                    }
                }
        }
    }

    public func add(host: String, port: UInt16): Unit {
        let key = "${host}:${port}"
        try {
            connMapLock.writeMutex.lock()
            var conn = connMap.get(key)
            match (conn) {
                case Some(v) =>
                    var connHolder = v
                    connHolder.connCount++
                    connMap.put(key, connHolder)
                case _ => 
                    var connHolder = ConnHolder()
                    connHolder.host = host
                    connHolder.port = port
                    connHolder.connCount = 1i32
                    connMap.put(key, connHolder)
            }
        } finally {
            connMapLock.writeMutex.unlock()
        }
    }

    public func remove(host: String, port: UInt16): Unit {
        let key = "${host}:${port}"
        try {
            connMapLock.writeMutex.lock()
            var conn = connMap.get(key)
            match (conn) {
                case Some(v) =>
                    var connHolder = v
                    connHolder.connCount--
                    if (connHolder.connCount <= 0) {
                        connMap.remove(key)
                    } else {
                        connMap.put(key, connHolder)
                    }
                case _ => ()
            }
        } finally {
            connMapLock.writeMutex.unlock()
        }
    }

    public func nextConnectionIndex(): Int64 {
        var ret = connIndex.fetchAdd(1i64)
        if (ret >= 10000) {
            // 最大轮转到10000
            connIndex.swap(0)
        }
        return ret
    }

    public func count(host: String, port: UInt16): Int32 {
        let key = "${host}:${port}"
        var ret = 0i32
        try {
            connMapLock.readMutex.lock()
            let conn = connMap.get(key)
            match (conn) {
                case Some(v) =>
                    ret = v.connCount
                case _ => ()
            }
        } finally {
            connMapLock.readMutex.unlock()
        }
        return ret
    }
}
