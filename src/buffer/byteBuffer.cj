/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file ByteBuffer class.
 */

package buffer

from std import collection.*
from std import math.*

/**
 * The class is ByteBuffer inherited from Collection<UInt8>
 * @author liyanqing14
 * @since 0.29.3
 */
public class ByteBuffer <: Collection<UInt8>{
    protected var buf: ArrayList<UInt8> =ArrayList<UInt8>()
    protected var offset: Int64 = 0
    protected var isReadOnly: Bool = false

    protected var mycapacity = 16

    /* Invariants: mark <= position <= limit <= capacity */
    public var mark: Int64 = -1
    public var position: Int64 = 0
    public var limit: Int64 = 0
    public var capacity: Int64 = 0

    protected var address: Int64 = 0

    protected var bigEndian: Bool = false
    /**
     * The Function is init constructor
     *
     * @since 0.29.3
     */
    public init () {
        this.buf = ArrayList<UInt8>()
        this.bigEndian = true
    }

    /**
     * The Function is init constructor
     *
     * @param len of Int64
     * @since 0.29.3
     */
    public init(len: Int64) {
        this.buf = if (len < 0) {
            ArrayList<UInt8>()
        } else {
            ArrayList<UInt8>(len)
        }
        this.bigEndian = true
    }

    private init(capacity: Int64, limit: Int64) {
        this(-1, 0, limit, capacity, ArrayList<UInt8>(capacity, {i => 0}), 0)
        this.bigEndian = true
    }

    private init(mark: Int64, position: Int64, limit: Int64, capacity: Int64) {
        if (capacity < 0){ throw Exception("cap < 0") }
        this.capacity = capacity
        if (mark >= 0) {
            if (mark > position) {
                throw Exception("mark > position: ( ${mark} > ${position} )")
            }
            this.mark = mark
        }
        setLimit(limit)
        setPosition(position)
    }

    private init(mark: Int64, position: Int64, limit: Int64,
                capacity: Int64, buf: ArrayList<UInt8>, offset: Int64) {
        this(mark, position, limit, capacity)
        this.buf = buf
        this.offset = offset
    }

    /**
     * The Function is init constructor
     *
     * @param buffs of Collection<UInt8>
     * @since 0.29.3
     */
    public init (buffs: Collection<UInt8>) {
        this(-1, 0, buffs.size, buffs.size)
        this.buf = ArrayList<UInt8>(buffs.size)
        for (b in buffs) {
            this.buf.append(b)
        }
        this.bigEndian = true
    }

    /**
     * The Function is init constructor
     *
     * @param buffs of Collection<UInt8>
     * @param isBig of Bool
     * @since 0.29.3
     */
    public init (buffs: Collection<UInt8>, isBig: Bool) {
        this.buf = ArrayList<UInt8>(buffs.size)
        for (b in buffs) {
            this.buf.append(b)
        }
        this.bigEndian = isBig

    }

    /**
     * The Function is init constructor
     *
     * @param isBig of Bool
     * @since 0.29.3
     */
    public init (isBig: Bool) {
        this.buf = ArrayList<UInt8>()
        this.bigEndian = isBig
    }

    /**
     * Allocates a new byte buffer.
     *
     * <p> The new buffer's position will be zero, its limit will be its
     * capacity, its mark will be undefined, each of its elements will be
     * initialized to zero, and its byte order will be
     * {@link ByteOrder#BIG_ENDIAN BIG_ENDIAN}.
     * It will have a {@link #array backing array}, and its
     * {@link #arrayOffset array offset} will be zero.
     *
     * @param  capacity The new buffer's capacity, in bytes
     *
     * @return  The new byte buffer
     *
     * @throws  IllegalArgumentException If the {@code capacity} is a negative integer
     */
    public static func allocate(capacity: Int64): ByteBuffer {
        if (capacity < 0) {
            throw Exception("capacity less than 0!")
        }
        return ByteBuffer(capacity, capacity)
    }

    /**
     * The Function is add
     *
     * @param b of UInt64
     * @since 0.29.3
     */
    public func add(b: UInt64) {
        if(this.bigEndian) {
            this.add(UInt32(b >> 32))
            this.add(UInt32(b & 0xffffffff))
        } else {
            this.add(UInt32(b & 0xffffffff))
            this.add(UInt32(b >> 32))
        }
    }

    /**
     * The Function is add
     *
     * @param b of UInt32
     * @since 0.29.3
     */
    public func add(b: UInt32) {
        if(this.bigEndian) {
            this.add(UInt16(b >> 16))
            this.add(UInt16(b & 0xffff))
        } else {
            this.add(UInt16(b & 0xffff))
            this.add(UInt16(b >> 16))
        }
    }

    /**
     * The Function is add
     *
     * @param b of UInt16
     * @since 0.29.3
     */
    public func add(b: UInt16) {
        if(this.bigEndian) {
            this.add(UInt8(b >> 8))
            this.add(UInt8(b & 0xff))
        } else {
            this.add(UInt8(b & 0xff))
            this.add(UInt8(b >> 8))
        }
    }

    /**
     * The Function is add
     *
     * @param b of UInt8
     * @since 0.29.3
     */
    public func add(b: UInt8) {
        this.buf.append(b)
        if (this.buf.size == this.mycapacity) {
            this.mycapacity = this.mycapacity << 1
        }
        this.capacity++
        this.limit++
    }

    /**
     * The Function is add
     *
     * @param msg of String
     * @since 0.29.3
     */
    public func add(msg: String) {
        if (msg.size == 0){
            return
        }
        let arr: Array<UInt8> = msg.toUtf8Array()
        for (u in arr){
            this.add(u)
        }
    }

    public func getCurAvail(): Int64 {
        return this.mycapacity - this.buf.size
    }

    /**
     * The Function is isEmpty
     *
     * @return Type of Bool
     * @since 0.29.3
     */
    public func isEmpty(): Bool {
        return this.buf.size == 0
    }

    /**
     * The Function is iterator
     *
     * @return Type of Iterator<UInt8>
     * @since 0.29.3
     */
    public func iterator(): Iterator<UInt8> {
        return this.buf.iterator()
    }

    /**
     * The Function is size
     *
     * @return Type of Int64
     * @since 0.29.3
     */
    public prop let size: Int64 {
        get() {
            return this.buf.size
        }
    }

    /**
     * The Function is slice
     *
     * @param range of Range<Int64>
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func slice(range: Range<Int64>): ByteBuffer {
        let newbuf: ArrayList<UInt8> = this.buf.slice(range)
        return ByteBuffer(newbuf)
    }

    /**
     * The Function is isNull
     *
     * @return Type of Bool
     * @since 0.29.3
     */
    public func isNull(): Bool {
        return this.capacity == 0
    }

    //Returns this buffer's limit.
    //Returns: The limit of this buffer
    /**
     * The Function is getLimit
     *
     * @return Type of Int64
     * @since 0.29.3
     */
    public func getLimit(): Int64 {
        return this.limit
    }

    //Returns this buffer's capacity.
    //Returns:The capacity of this buffer
    /**
     * The Function is getCapacity
     *
     * @return Type of Int64
     * @since 0.29.3
     */
    public func getCapacity(): Int64 {
        return this.capacity
    }

    /**
     * Returns this buffer's position.
     *
     * @return  The position of this buffer
     */
    public func getPosition(): Int64 {
        return this.position
    }

    /**
     * The Function is setPosition
     *
     * @param newPosition of Int64
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func setPosition(newPosition: Int64): ByteBuffer {
        if (newPosition > limit || newPosition < 0) {
            throw Exception("newPosition = ${newPosition}")
        }
        if (mark > newPosition) { mark = -1 }
        position = newPosition
        return this
    }

    /**
     * Sets this buffer's limit.  If the position is larger than the new limit
     * then it is set to the new limit.  If the mark is defined and larger than
     * the new limit then it is discarded.
     *
     * @param  newLimit
     *         The new limit value; must be non-negative
     *         and no larger than this buffer's capacity
     *
     * @return  This buffer
     *
     * @throws  IllegalArgumentException
     *          If the preconditions on {@code newLimit} do not hold
     */
    public func setLimit(newLimit: Int64): ByteBuffer {
        if (newLimit > capacity || newLimit < 0) {
            throw Exception("newLimit = ${newLimit}")
        }
        limit = newLimit
        if (position > newLimit) {
            position = newLimit
        }
        if (mark > newLimit) {
            mark = -1
        }
        return this
    }

    //Returns the number of elements between the current position and the limit.
    //Returns:The number of elements remaining in this buffer
    /**
     * The Function is remaining
     *
     * @return Type of Int64
     * @since 0.29.3
     */
    public func remaining(): Int64 {
        var rem: Int64 = limit - position
        if (rem < 0) { rem = 0 }
        return rem
    }

    /**
     * The Function is equals
     *
     * @param ob of ByteBuffer
     *
     * @return Type of Bool
     * @since 0.29.3
     */
    public func equals(ob: ByteBuffer): Bool {
        let thisPos: Int64 = this.position
        let thisRem: Int64 = this.limit - thisPos
        let obPos: Int64 = ob.getPosition()
        let obRem: Int64 = ob.getLimit() - obPos
        if (thisRem < 0 || thisRem != obRem) {
            return false
        }
        return this.buf == ob.buf
    }

    /**
     * The Function is put
     *
     * @param flags of UInt8
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func put(flags: UInt8): ByteBuffer {
        buf[ix(nextPutIndex())] = flags
        return this
    }

    /**
     * The Function is put
     *
     * @param i of Int64
     * @param x of UInt8
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func put(i: Int64, x: UInt8): ByteBuffer {
        buf[ix(checkIndex(i))] = x
        return this
    }
    func checkIndex(i: Int64): Int64 {
        if ((i < 0) || (i >= limit)) {
            throw IndexOutOfBoundsException("i = ${i}")
        }
        return i
    }

    /**
     * The Function is put
     *
     * @param src of Array<UInt8>
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func put(src: Array<UInt8>): ByteBuffer {
        return put(src, 0, src.size)
    }

    /**
     * The Function is put
     *
     * @param src of Array<UInt8>
     * @param offset of Int64
     * @param length of Int64
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func put(src: Array<UInt8>, offset: Int64, length: Int64): ByteBuffer {
        let num: Int64 = src.size
        if ((num | offset | num) < 0 || length > num - offset) {
            throw Exception("the num is error: src.size() = ${num}, offset = ${offset}, length = ${length}")
        }
        let pos: Int64 = getPosition()
        if (length > getLimit() - pos) {
            throw Exception("buffer over flow, length > limit() - pos")
        }
        putArray(pos, src, offset, length);
        setPosition(pos + length)
        return this
    }

    private func putArray(index: Int64, src: Array<UInt8>, offset: Int64, length: Int64): ByteBuffer {
        let end: Int64 = offset + length
        var indexi: Int64 = offset
        var indexj: Int64 = index
        for (i in offset..end) {
            this.put(indexj, src[indexi])
            indexi++
            indexj++
        }
        return this
    }

    protected func ix(num: Int64): Int64 {
        return num + offset
    }

    protected func nextPutIndex(): Int64 {
        let p: Int64 = position
        if (p >= limit) { throw Exception("p >= limit") }
        this.position = p + 1
        return p
    }

    protected func nextPutIndex(num: Int64): Int64 {
        let p: Int64 = position
        if (limit - p < num) { throw Exception("Over flow the buf!") }
        this.position = p + num
        return p
    }

    /**
     * The Function is put
     *
     * @param src of ByteBuffer
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func put(src: ByteBuffer): ByteBuffer {
        var srcPos: Int64 = src.getPosition()
        var srcLim: Int64 = src.getLimit()
        var srcRem: Int64 = 0
        if (srcPos <= srcLim) { srcRem = srcLim - srcPos }
        var pos: Int64 = this.position
        var lim: Int64 = this.limit
        var rem: Int64 = 0
        if (pos <= lim) { rem = lim - pos }
        if (srcRem > rem) { throw Exception("BufferOverflow") }
        var srcBase: ArrayList<UInt8> = src.base()

        if (srcBase.isEmpty()) { throw Exception("ByteBuffer src is empty.") }

        var base: ArrayList<UInt8> = base()
        if (base.isEmpty()) { throw Exception("this ByteBuffer is empty.") }

        var srcAddr: Int64 = src.address + (srcPos << 0)
        var addr: Int64 = this.address + (pos << 0)
        var len: Int64 = srcRem << 0
        if (len > 0) {
            for (i in 0..len) {
                base[addr + i] = srcBase[srcAddr + i]
            }
        }
        setPosition(pos + srcRem)
        src.setPosition(srcPos + srcRem)
        return this
    }

    private func base(): ArrayList<UInt8> {
        return this.buf
    }

    public func getBuf(): ArrayList<UInt8> {
        return this.buf.clone()
    }

    /**
     * Tells whether there are any elements between the current position and
     * the limit.
     *
     * @return  {@code true} if, and only if, there is at least one element
     *          remaining in this buffer
     */
    public func hasRemaining(): Bool {
        return this.position < this.limit
    }

    static func checkBounds(off: Int64, len: Int64, size: Int64): Unit {
        if ((off | len | (off + len) | (size - (off + len))) < 0) {
            throw IndexOutOfBoundsException()
        }
    }

    /**
     * The Function is get
     *
     * @param dst of Array<UInt8>
     * @param offset of Int64
     * @param length of Int64
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func get(dst: Array<UInt8>, offset: Int64, length: Int64): ByteBuffer {
        checkBounds(offset, length, dst.size)
        if (length > remaining()) { throw IndexOutOfBoundsException() }
        let end: Int64 = offset + length
        for (i in offset..end) {
            dst[i] = get()
        }
        return this
    }

    /**
     * The Function is get
     *
     * @return Type of UInt8
     * @since 0.29.3
     */
    public func get(): UInt8 {
        return buf[nextGetIndex()]
    }

    public func nextGetIndex(): Int64 {
        if (position >= limit) {
            throw Exception("position >= limit")
        }
        let num: Int64 = position
        position++
        return num
    }

    public func nextGetIndex(num: Int64): Int64 {
        if (limit - position < num) {
            throw Exception("limit - position < num")
        }
        let nums: Int64 = position
        position += num
        return nums
    }

    /**
     * Relative <i>get</i> method for reading an int value.
     *
     * <p> Reads the next four bytes at this buffer's current position,
     * composing them into an int value according to the current byte order,
     * and then increments the position by four.  </p>
     *
     * @return  The int value at the buffer's current position
     *
     * @throws  BufferUnderflowException
     *          If there are fewer than four bytes
     *          remaining in this buffer
     */
    public func getInt(): Int64 {
        if (remaining() < 4) { throw Exception("remaining() < 4") }
        var val: Int64 = getByte()
        val = (val << 8) + getByte()
        val = (val << 8) + getByte()
        val = (val << 8) + getByte()
        return val
    }

    /**
     * Relative <i>get</i> method for reading a short value.
     *
     * Reads the next two bytes at this buffer's current position,
     * composing them into a short value according to the current byte order,
     * and then increments the position by two.
     *
     * @return  The short value at the buffer's current position
     *
     * @throws  BufferUnderflowException
     *          If there are fewer than two bytes
     *          remaining in this buffer
     */
    public func getShort(): Int64 {
        if (remaining() < 2) {
            throw Exception("remaining() < 2")
        }
        var val: Int64 = getByte()
        val = (val << 8) + getByte()
        return val
    }

    /**
     * The Function is getByte
     *
     * @return Type of Int64
     * @since 0.29.3
     */
    public func getByte(): Int64 {
        let num: Int64 = Int64(get()) & 0xff
        return num
    }

    /**
     * The Function is flip
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func flip(): ByteBuffer {
        limit = position
        position = 0
        mark = -1
        return this
    }

    /**
     * The Function is putShort
     *
     * @param num of Int16
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func putShort(num: Int16): ByteBuffer {
        putShortParts(UInt8((num >> 0) & 0xff),
                      UInt8((num >> 8) & 0xff))
        return this
    }

    /**
     * The Function is putInt
     *
     * @param num of Int64
     *
     * @return Type of ByteBuffer
     * @since 0.29.3
     */
    public func putInt(num: Int64): ByteBuffer {
        putIntParts(UInt8((num >> 0) & 0xff),
                    UInt8((num >> 8) & 0xff),
                    UInt8((num >> 16) & 0xff),
                    UInt8((num >> 24) & 0xff))
        return this
    }

    private func putShortParts(i0: UInt8, i1: UInt8): Unit {
        putByte(i1)
        putByte(i0)
    }

    private func putIntParts(i0: UInt8, i1: UInt8, i2: UInt8, i3: UInt8): Unit {
        putByte(i3)
        putByte(i2)
        putByte(i1)
        putByte(i0)
    }

    private func putByte(offset: Int64, val: UInt8): Unit {
        buf.set(offset, val)
        position++
    }

    private func putByte(val: UInt8): Unit {
        buf.set(position, val)
        position++
    }

    public func reset(): Unit {
        this.buf = ArrayList<UInt8>()
        this.offset = 0
        this.mark = -1
        this.position = 0
        this.limit = 0
        this.capacity = 0
    }

}

extend ByteBuffer <: ToString {
    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.29.3
     */
    public func toString(): String {
        return "bigEndian=${bigEndian}, buf=${buf.toString()}"
    }
}