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
package opengauss.slog

import stdx.log.*
import std.sync.*
import stdx.logger.*
import std.env.*

let logger = Box<Logger>(SimpleLogger(getStdOut()))
var defaultLogger = AtomicReference<Box<Logger>>(logger)
public func Default(): Logger {
    return defaultLogger.load().value
}
public func setDefault(l: Logger) {
    let box = Box<Logger>(l)
    defaultLogger.store(box)
}
