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
package interx

from std import database.sql.*
from std import sync.*
from std import time.*
import slog.*
import proto3.*

public struct ServerUserPasswordInterceptorContext {
    public let addr: (String, UInt16)
    public init(addr: (String, UInt16)) {
        this.addr = addr
    }
}

public interface ServerUserPasswordInterceptorInteface <: Interceptor {
    func getServerUserPassword(context: ServerUserPasswordInterceptorContext): ?(String, String)
}

public class ServerUserPasswordInterceptorManager {
    var interceptors = ArrayList<ServerUserPasswordInterceptorInteface>()
    var interceptorcount = 0i64
    let interceptorsLock = ReentrantReadWriteMutex()

    static let instLock = ReentrantMutex()
    static var inst: ?ServerUserPasswordInterceptorManager = Option<ServerUserPasswordInterceptorManager>.None

    let logger = slog.Default()

    public static func instance(): ServerUserPasswordInterceptorManager {
        match (inst) {
            case Some(v) => return v
            case _ => synchronized(instLock) {
                match (inst) {
                    case Some(v) => return v
                    case _ =>
                        var ret = ServerUserPasswordInterceptorManager()
                        inst = ret
                        return ret
                }
            }
        }
    }

    public func isInterceptorEnable(): Bool {
        return (interceptorcount > 0) && isDisableInterceptor()
    }

    public func registerInterceptor(interceptor: ServerUserPasswordInterceptorInteface): Unit {
        var add = false
        var index = 0i64
        try {
            interceptorsLock.writeMutex.lock()
            for (itcpt in interceptors) {
                if (interceptor.name() == itcpt.name()) {
                    throw SqlException("the interceptor ${interceptor.name()} exists already")
                }
            }
            for (itcpt in interceptors) {
                if (interceptor.priority() > itcpt.priority()) {
                    interceptors.insert(index, interceptor)
                    add = true
                    break
                }
                index++
            }
            if (!add) {
                interceptors.append(interceptor)
            }
            interceptorcount = interceptors.size
        } finally {
            interceptorsLock.writeMutex.unlock()
        }
    }

    public func unregisterInterceptor(name: String): Unit {
        try {
            interceptorsLock.writeMutex.lock()
            var index = 0
            for (itcpt in interceptors) {
                if (name == itcpt.name()) {
                    break
                }
                index++
            }
            if (index < interceptors.size) {
                interceptors.remove(index)
            }
            interceptorcount = interceptors.size
        } finally {
            interceptorsLock.writeMutex.unlock()
        }
    }

    public func listInterceptors(): ArrayList<ServerUserPasswordInterceptorInteface> {
        var ret = ArrayList<ServerUserPasswordInterceptorInteface>()
        try {
            interceptorsLock.readMutex.lock()
            for (itcpt in interceptors) {
                ret.append(itcpt)
            }
        } finally {
            interceptorsLock.readMutex.unlock()
        }
        return ret
    }

    public func getServerUserPassword(context: ServerUserPasswordInterceptorContext): ?(String, String) {
        var ret = Option<(String, String)>.None
        if (isDisableInterceptor()) {
            return ret
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                ret = inter.getServerUserPassword(context)
                match (ret) {
                    case Some(v) => break
                    case _ => ()
                }
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex: Exception) {
                logger.error("interceptor ${inter.name()} getServerUserPassword error. ${ex.toString()}")
            }
        }
        return ret
    }
}
