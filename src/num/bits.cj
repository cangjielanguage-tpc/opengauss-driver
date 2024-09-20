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
package num

public func Float16Bits(f: Float16): UInt16 {
    let arr = Array<Byte>(2, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pf = CPointer<Float16>(mem.pointer)
    unsafe { pf.write(f) }
    let pui = CPointer<UInt16>(pf)
    unsafe {
        let bits = pui.read()
        releaseArrayRawData(mem)
        return bits
    }
}

public func Float32Bits(f: Float32): UInt32 {
    let arr = Array<Byte>(4, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pf = CPointer<Float32>(mem.pointer)
    unsafe { pf.write(f) }
    let pui = CPointer<UInt32>(pf)
    unsafe {
        let bits = pui.read()
        releaseArrayRawData(mem)
        return bits
    }
}

public func Float64Bits(f: Float64): UInt64 {
    let arr = Array<Byte>(8, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pf = CPointer<Float64>(mem.pointer)
    unsafe { pf.write(f) }
    let pui = CPointer<UInt64>(pf)
    unsafe {
        let bits = pui.read()
        releaseArrayRawData(mem)
        return bits
    }
}

public func Float16FromBits(n: UInt16): Float16 {
    let arr = Array<Byte>(2, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pui = CPointer<UInt16>(mem.pointer)
    unsafe { pui.write(n) }
    let pf = CPointer<Float16>(pui)
    unsafe {
        let f = pf.read()
        releaseArrayRawData(mem)
        return f
    }
}

public func Float32FromBits(n: UInt32): Float32 {
    let arr = Array<Byte>(4, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pui = CPointer<UInt32>(mem.pointer)
    unsafe { pui.write(n) }
    let pf = CPointer<Float32>(pui)
    unsafe {
        let f = pf.read()
        releaseArrayRawData(mem)
        return f
    }
}

public func Float64FromBits(n: UInt64): Float64 {
    let arr = Array<Byte>(8, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pui = CPointer<UInt64>(mem.pointer)
    unsafe { pui.write(n) }
    let pf = CPointer<Float64>(pui)
    unsafe {
        let f = pf.read()
        releaseArrayRawData(mem)
        return f
    }
}
