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

from std import collection.*
import slog.*

public struct StmtInterceptorContext {
    public let pgConnContext: PgConnInterceptorContext
    public let stmtId: Int64
    public let sql: String
    public init(context: PgConnInterceptorContext, stmtId: Int64, sql: String) {
        this.pgConnContext = context
        this.stmtId = stmtId
        this.sql = sql
    }
}


public interface StmtInterceptorInteface <: Interceptor {
    func queryStart(context: StmtInterceptorContext): Unit
    func querySuccess(context: StmtInterceptorContext): Unit
    func queryException(context: StmtInterceptorContext, ex: Exception): Unit
    func updateStart(context: StmtInterceptorContext): Unit
    func updateSuccess(context: StmtInterceptorContext): Unit
    func updateException(context: StmtInterceptorContext, ex: Exception): Unit
}


public class StmtInterceptorManager {
    var interceptors = ArrayList<StmtInterceptorInteface>()
    var interceptorcount = 0i64
    let interceptorsLock = ReentrantReadWriteMutex()

    static let instLock = ReentrantMutex()
    static var inst: ?StmtInterceptorManager = Option<StmtInterceptorManager>.None

    let logger = slog.Default()

    public static func instance(): StmtInterceptorManager {
        match (inst) {
            case Some(v) => return v
            case _ => synchronized(instLock) {
                match (inst) {
                    case Some(v) => return v
                    case _ =>
                        var ret = StmtInterceptorManager()
                        inst = ret
                        return ret
                }
            }
        }
    }

    public func isInterceptorEnable(): Bool {
        return (interceptorcount > 0) && isDisableInterceptor()
    }

    public func registerInterceptor(interceptor: StmtInterceptorInteface): Unit {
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

    public func listInterceptors(): ArrayList<StmtInterceptorInteface> {
        var ret = ArrayList<StmtInterceptorInteface>()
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

    public func queryStart(context: StmtInterceptorContext): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.queryStart(context)
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex: Exception) {
                logger.error("interceptor ${inter.name()} queryStart error. ${ex.toString()}")
            }
        }
    }

    public func querySuccess(context: StmtInterceptorContext): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.querySuccess(context)
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex: Exception) {
                logger.error("interceptor ${inter.name()} queryEnd error. ${ex.toString()}")
            }
        }
    }

    public func queryException(context: StmtInterceptorContext, ex: Exception): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.queryException(context, ex)
            } catch (ex2: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex2.toString()}")
                throw ex2
            } catch (ex2: Exception) {
                logger.error("interceptor ${inter.name()} queryException error. ${ex2.toString()}")
            }
        }
    }

    public func updateStart(context: StmtInterceptorContext): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.updateStart(context)
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex: Exception) {
                logger.error("interceptor ${inter.name()} updateStart error. ${ex.toString()}")
            }
        }
    }

    public func updateSuccess(context: StmtInterceptorContext): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.updateSuccess(context)
            } catch (ex: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex.toString()}")
                throw ex
            } catch (ex: Exception) {
                logger.error("interceptor ${inter.name()} updateEnd error. ${ex.toString()}")
            }
        }
    }

    public func updateException(context: StmtInterceptorContext, ex: Exception): Unit {
        if (isDisableInterceptor()) {
            return
        }
        var inters = listInterceptors()
        for (inter in inters) {
            try {
                inter.updateException(context, ex)
            } catch (ex2: InterceptorBreakException) {
                // 如果是这个异常，那么直接往外抛出
                logger.error("interceptor ${inter.name()} throws InterceptorBreakException. ${ex2.toString()}")
                throw ex2
            } catch (ex2: Exception) {
                logger.error("interceptor ${inter.name()} updateException error. ${ex2.toString()}")
            }
        }
    }
}
