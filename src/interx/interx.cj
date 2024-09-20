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

public interface Interceptor {
    // 名称，相同类型的interceptor名称不能重复
    func name(): String
    // 优先级，越大，越优先执行
    func priority(): Int32
}

public class InterceptorBreakException <: Exception {
    public init() {
        super()
    }

    public init(message: String) {
        super(message)
    }
}

let disableInterx = ThreadLocal<Bool>()
public func disableInterceptor(): Unit {
    disableInterx.set(true)
}

public func isDisableInterceptor(): Bool {
    match(disableInterx.get()) {
        case Some(v) => return v
        case _ => return false
    }
}

public func enableInterceptor(): Unit {
    disableInterx.set(false)
}
