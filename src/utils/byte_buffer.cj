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
/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file ByteBuffer class.
 */

package opengauss.utils

internal import std.collection.*
internal import std.math.*
internal import std.format.*

/**
 * The class is ByteBuffer inherited from Collection<UInt8>
 * @author liyanqing14
 * @since 0.29.3
 */
public class ByteBuffer {
    static const CAP = 32
    var buf: Array<Byte>
    var start: Int64
    var _length: Int64

    public init() {
        this(CAP)
    }

    public init(len: Int64) {
        buf = Array<Byte>(len, item: 0)
        start = 0
        _length = 0
    }
    public init(src: Array<Byte>) {
        buf = src
        start = 0
        _length = src.size
    }

    public func bytes(): Array<Byte> {
        return buf.slice(start, _length)
    }

    public func read(n: Int64): Array<Byte> {
        let arr = buf.slice(start, n)
        start += n
        _length -= n
        return arr
    }
    public func read(buffer: Array<Byte>) {
        let bufSize = buffer.size
        let len = if (bufSize < _length) {
            bufSize
        } else {
            _length
        }
        buf.copyTo(buffer, start, 0, len)
        start += len
        _length -= len
    }
    public func readByte(): ?Byte {
        if (_length == 0) {
            return None
        }
        let val = buf[start]
        start++
        _length--
        return val
    }
    public func write(buffer: Array<Byte>) {
        let bufSize = buffer.size
        reserve(bufSize)
        if (_length >= 0) {
            buffer.copyTo(buf, 0, start + _length, bufSize)
            _length += bufSize
        } else {
            buffer.copyTo(buf, 0, start, bufSize)
            _length += bufSize
        }
    }
    public func reserve(addition: Int64) {
        if (addition < 0) {
            return
        }
        if (_length >= 0 && buf.size - start - _length >= addition) {
            return
        }
        if (_length < 0 && buf.size - start >= addition) {
            return
        }
        let growSize = if (_length >= 0) {
            checkGrowSize(buf.size, addition)
        } else {
            checkGrowSize(start, addition)
        }
        grow(growSize)
    }
    private func grow(minCap: Int64) {
        let oldcap = buf.size
        var newcap = checkGrowSize(oldcap, (oldcap >> 1))
        if (newcap < minCap) {
            newcap = minCap
        }
        let newbuf = Array<Byte>(newcap, item: 0)
        buf.copyTo(newbuf, 0, 0, start + _length)
        this.buf = newbuf
    }
    private func checkGrowSize(oldSize: Int64, newSize: Int64): Int64 {
        try {
            return oldSize + newSize
        } catch (e: OverflowException) {
            throw e
        }
    }
    public func add(b: UInt64): Unit {
        reserve(8)
        b.toBeBytes(buf[_length..])
        _length += 8
    }

    @OverflowWrapping
    public func add(b: Int64): Unit {
        this.add(UInt64(b))
    }

    public func add(b: UInt32): Unit {
        reserve(4)
        b.toBeBytes(buf[_length..])
        _length += 4
    }

    @OverflowWrapping
    public func add(b: Int32): Unit {
        this.add(UInt32(b))
    }

    public func add(b: UInt16): Unit {
        reserve(2)
        b.toBeBytes(buf[_length..])
        _length += 2
    }

    @OverflowWrapping
    public func add(b: Int16): Unit {
        this.add(UInt16(b))
    }

    public func add(b: UInt8): Unit {
        reserve(1)
        b.toBeBytes(buf[_length..])
        _length += 1
    }

    @OverflowWrapping
    public func add(b: Int8): Unit {
        this.add(UInt8(b))
    }

    public func add(msg: String): Unit {
        if (msg.size == 0) {
            return
        }
        unsafe { write(msg.rawData()) }
    }

    public func add(arr: Array<UInt8>): Unit {
        write(arr)
    }

    public prop size: Int64 {
        get() {
            return this.buf.size
        }
    }

    public func remaining(): Int64 {
        return _length
    }

    public func getBuf(): Array<UInt8> {
        return bytes()
    }

    public func get(): UInt8 {
        return readByte().getOrThrow()
    }

    public func getNTString(): String {
        match (buf[start..].indexOf(0)) {
            case Some(i) =>
                let s = unsafe { String.fromUtf8Unchecked(buf[start..start + i]) }
                start += i + 1
                _length -= (i + 1)
                return s
            case _ => return ""
        }
    }

    public func getUInt64(): UInt64 {
        if (remaining() < 8) {
            throw Exception("remaining() < 8")
        }
        let val = UInt64.fromBeBytes(buf[start..])
        start += 8
        _length -= 8
        return val
    }

    public func getInt64(): Int64 {
        return Int64(getUInt64())
    }
    public func getUInt32(): UInt32 {
        if (remaining() < 4) {
            throw Exception("remaining() < 4")
        }
        let val = UInt32.fromBeBytes(buf[start..])
        start += 4
        _length -= 4
        return val
    }

    @OverflowWrapping
    public func getInt32(): Int32 {
        return Int32(getUInt32())
    }

    public func getUInt16(): UInt16 {
        if (remaining() < 2) {
            throw Exception("remaining() < 2")
        }
        let val = UInt16.fromBeBytes(buf[start..])
        start += 2
        _length -= 2
        return val
    }

    @OverflowWrapping
    public func getInt16(): Int16 {
        return Int16(getUInt16())
    }

    public func getUInt8(): UInt8 {
        let num: UInt8 = UInt8(get()) & 0xff
        return num
    }

    @OverflowWrapping
    public func getInt8(): Int8 {
        return Int8(getUInt8())
    }

    public func getByte(): Byte {
        let num: Byte = getUInt8()
        return num
    }
}

extend ByteBuffer <: ToString {
    public func toString(): String {
        var sb = StringBuilder()
        for (i in 0..buf.size) {
            sb.append(buf[i].format("#x"))
            sb.append(" ")
        }
        return "buf=${sb.toString()}"
    }
}
