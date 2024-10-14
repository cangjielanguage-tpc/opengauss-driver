/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package opengauss.utils

import std.collection.*
import std.math.*
import std.format.*

public class ReadOnlyBuffer {
    protected var buf: Array<UInt8> = Array<UInt8>()

    public var position: Int64 = 0

    protected var bigEndian: Bool = false

    public init(buffs: Array<UInt8>) {
        this.buf = buffs
        this.bigEndian = true
    }

    public init(buffs: Array<UInt8>, isBig: Bool) {
        this.buf = buffs
        this.bigEndian = isBig
    }

    public func isEmpty(): Bool {
        return this.buf.size == 0
    }

    public prop size: Int64 {
        get() {
            return this.buf.size
        }
    }

    public func getPosition(): Int64 {
        return this.position
    }

    public func setPosition(newPosition: Int64): ReadOnlyBuffer {
        if (newPosition > buf.size || newPosition < 0) {
            throw Exception("newPosition = ${newPosition} and limit = ${buf.size}")
        }
        position = newPosition
        return this
    }

    public func remaining(): Int64 {
        var rem: Int64 = buf.size - position
        if (rem < 0) {
            rem = 0
        }
        return rem
    }

    public func equals(ob: ReadOnlyBuffer): Bool {
        let thisPos: Int64 = this.position
        let thisRem: Int64 = buf.size - thisPos
        let obPos: Int64 = ob.getPosition()
        let obRem: Int64 = ob.size - obPos
        if (thisRem < 0 || thisRem != obRem) {
            return false
        }
        return this.buf == ob.buf
    }

    func checkIndex(i: Int64): Int64 {
        if ((i < 0) || (i >= buf.size)) {
            throw IndexOutOfBoundsException("i = ${i}")
        }
        return i
    }

    public func getBuf(): Array<UInt8> {
        return this.buf.clone()
    }

    public func hasRemaining(): Bool {
        return this.position < this.buf.size
    }

    static func checkBounds(off: Int64, len: Int64, size: Int64): Unit {
        if ((off | len | (off + len) | (size - (off + len))) < 0) {
            throw IndexOutOfBoundsException()
        }
    }

    public func get(length: Int64): Array<UInt8> {
        if (position + length > buf.size) {
            throw Exception("position(${position}) + length(${length}) > limit(${buf.size})")
        }
        var tmppos = position
        position += length
        return buf[tmppos..position]
    }

    public func get(dst: Array<UInt8>, offset: Int64, length: Int64): ReadOnlyBuffer {
        checkBounds(offset, length, dst.size)
        if (length > remaining()) {
            throw IndexOutOfBoundsException()
        }
        let end: Int64 = offset + length
        for (i in offset..end) {
            dst[i] = get()
        }
        return this
    }

    public func get(): UInt8 {
        return buf[nextGetIndex()]
    }

    public func nextGetIndex(): Int64 {
        if (position >= buf.size) {
            throw Exception("position(${position}) >= limit(${buf.size})")
        }
        let num: Int64 = position
        position++
        return num
    }

    public func nextGetIndex(num: Int64): Int64 {
        if (buf.size - position < num) {
            throw Exception("limit(${buf.size}) - position(${position}) < num(${num})")
        }
        let nums: Int64 = position
        position += num
        return nums
    }

    public func getString(): String {
        // var sb = ArrayList<Byte>()
        // var c: UInt8 = 0
        // while (true) {
        //     c = getByte()
        //     if (c == 0) {
        //         break
        //     }
        //     sb.append(c)
        // }
        // return String.fromUtf8(unsafe { sb.getRawArray()[0..sb.size] })
        var tmppos = position;
        position = buf.size
        return String.fromUtf8(unsafe{buf[tmppos..]})
    }

    public func getNTString(): String {
        var sb = ArrayList<Rune>()
        var c: UInt8 = 0
        while (true) {
            c = getByte()
            if (c == 0) {
                break
            }
            sb.append(Rune(c))
        }
        return String(sb)
    }

    public func getInt64(): Int64 {
        return Int64(getUInt64())
    }

    public func getUInt64(): UInt64 {
        if (remaining() < 8) {
            throw Exception("remaining(${remaining()}) < 8")
        }
        var val: UInt64 = UInt64(getByte())
        val = (val << 8) + UInt64(getByte())
        val = (val << 8) + UInt64(getByte())
        val = (val << 8) + UInt64(getByte())
        val = (val << 8) + UInt64(getByte())
        val = (val << 8) + UInt64(getByte())
        val = (val << 8) + UInt64(getByte())
        val = (val << 8) + UInt64(getByte())
        return val
    }

    public func getUInt32(): UInt32 {
        if (remaining() < 4) {
            throw Exception("remaining(${remaining()}) < 4")
        }
        var val: UInt32 = UInt32(getByte())
        val = (val << 8) + UInt32(getByte())
        val = (val << 8) + UInt32(getByte())
        val = (val << 8) + UInt32(getByte())
        return val
    }

    public func getInt32(): Int32 {
        return Int32(getUInt32())
    }

    public func getUInt16(): UInt16 {
        if (remaining() < 2) {
            throw Exception("remaining(${remaining()}) < 2")
        }
        var val: UInt16 = UInt16(getByte())
        val = (val << 8) + UInt16(getByte())
        return val
    }

    public func getInt16(): Int16 {
        return Int16(getUInt16())
    }

    public func getUInt8(): UInt8 {
        let num: UInt8 = UInt8(get()) & 0xff
        return num
    }

    public func getByte(): Byte {
        let num: Byte = getUInt8()
        return num
    }

    public func getInt8(): Int8 {
        return Int8(getUInt8())
    }

    public func reset(): Unit {
        this.position = 0
    }
}

extend ReadOnlyBuffer <: ToString {
    public func toString(): String {
        var sb = StringBuilder()
        for (i in 0..buf.size) {
            sb.append(buf[i].format("#x"))
            sb.append(" ")
        }
        return "bigEndian=${bigEndian}, buf=${sb.toString()}"
    }
}
