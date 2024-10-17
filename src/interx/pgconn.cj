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
import slog.*

public struct PgConnInterceptorContext {
    public let connId: Int64
    public let threadid: String
    public let host: String
    public let port: UInt16
    public init(connId: Int64, threadid: String, host: String, port: UInt16) {
        this.connId = connId
        this.threadid = threadid
        this.host = host
        this.port = port
    }
}

public interface PgConnInterceptorInteface <: Interceptor {
    func connectStart(context: PgConnInterceptorContext): Unit
    func connectSuccess(context: PgConnInterceptorContext): Unit
    func connectException(context: PgConnInterceptorContext, ex: Exception): Unit
    func close(context: PgConnInterceptorContext): Unit
}

public class PgConnInterceptorManager {
    var interceptors = ArrayList<PgConnInterceptorInteface>()
    var interceptorcount = 0i64
    let interceptorsLock = ReentrantReadWriteMutex()

    static let instLock = ReentrantMutex()
    static var inst: ?PgConnInterceptorManager = Option<PgConnInterceptorManager>.None

    let logger = slog.Default()

    public static func instance(): PgConnInterceptorManager {
        match (inst) {
            case Some(v) => return v
            case _ => synchronized(instLock) {
                match (inst) {
                    case Some(v) => return v
                    case _ =>
                        var ret = PgConnInterceptorManager()
                        inst = ret
                        return ret
                }
            }
        }
    }

    public func isInterceptorEnable(): Bool {
        return (interceptorcount > 0) && isDisableInterceptor()
    }

    public func registerInterceptor(interceptor: PgConnInterceptorInteface): Unit {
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

    public func listInterceptors(): ArrayList<PgConnInterceptorInteface> {
        var ret = ArrayList<PgConnInterceptorInteface>()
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

    public func connectStart(context: PgConnInterceptorContext): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.connectStart(context)
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex: Exception) {
                logger.error("interceptor ${inter.name()} connectStart error. ${ex.toString()}")
            }
        }
    }

    public func connectSuccess(context: PgConnInterceptorContext): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.connectSuccess(context)
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex: Exception) {
                logger.error("interceptor ${inter.name()} connectSuccess error. ${ex.toString()}")
            }
        }
    }

    public func connectException(context: PgConnInterceptorContext, ex: Exception): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.connectException(context, ex)
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex2: Exception) {
                logger.error("interceptor ${inter.name()} connectException error. ${ex2.toString()}")
            }
        }
    }

    public func close(context: PgConnInterceptorContext): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.close(context)
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex: Exception) {
                logger.error("interceptor ${inter.name()} close error. ${ex.toString()}")
            }
        }
    }
}
