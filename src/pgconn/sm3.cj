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
package opengauss.pgconn

internal import std.sync.AtomicBool

public class SM3 <: Digest & Resource {
    static const SM3_DIGEST_LENGTH = 32
    static const SM3_CBLOCK = 64
    static const SM3_LBLOCK = SM3_CBLOCK / 4

    let mdType = unsafe { EVP_sm3() }
    let mdctx: CPointer<EVP_MD_CTX>
    let _isClosed = AtomicBool(false)

    public prop algorithm: String{
        get() {
            "SM3"
        }
    }

    public init() {
        unsafe {
            mdctx = EVP_MD_CTX_new()
            EVP_MD_CTX_reset(mdctx)
            EVP_DigestInit_ex(mdctx, mdType, CPointer<Unit>())
        }
    }

    ~init() {
        _isClosed.store(true)
        if (!_isClosed.load()) {
            unsafe {
                EVP_MD_CTX_free(mdctx)
            }
        }
    }

    public func isClosed() {
        _isClosed.load()
    }

    public func close() {
        _isClosed.store(true)
        if (!_isClosed.load()) {
            unsafe {
                EVP_MD_CTX_free(mdctx)
            }
        }
    }

    public prop size: Int64 {
        get() {
            return SM3_DIGEST_LENGTH
        }
    }

    public prop blockSize: Int64 {
        get() {
            return SM3_CBLOCK
        }
    }

    public func write(data: Array<Byte>): Unit {
        unsafe {
            let cph = acquireArrayRawData(data)
            EVP_DigestUpdate(mdctx, cph.pointer, data.size)
            releaseArrayRawData(cph)
        }
    }

    public func finish(to!:Array<Byte>): Unit {
        var md_len: UIntNative = 0
        unsafe {
            let cph = acquireArrayRawData(to)
            EVP_DigestFinal_ex(mdctx, cph.pointer, inout md_len)
            releaseArrayRawData(cph)
        }
    }

    public func finish(): Array<Byte> {
        let md = Array<Byte>(this.size, repeat: 0)
        var md_len: UIntNative = 0
        unsafe {
            let cph = acquireArrayRawData(md)
            EVP_DigestFinal_ex(mdctx, cph.pointer, inout md_len)
            releaseArrayRawData(cph)
        }
        return md
    }

    public func reset(): Unit {
        unsafe {
            EVP_DigestInit_ex(mdctx, mdType, CPointer<Unit>())
        }
    }
}

type EVP_MD = Unit

foreign func EVP_sm3(): CPointer<EVP_MD>

type EVP_MD_CTX = Unit

foreign func EVP_MD_CTX_new(): CPointer<EVP_MD_CTX>

foreign func EVP_MD_CTX_reset(ctx: CPointer<EVP_MD_CTX>): IntNative

foreign func EVP_MD_CTX_free(ctx: CPointer<EVP_MD_CTX>): Unit

type ENGINE = Unit

foreign func EVP_DigestInit_ex(ctx: CPointer<EVP_MD_CTX>, mdType: CPointer<EVP_MD>, impl: CPointer<ENGINE>): IntNative

foreign func EVP_DigestUpdate(ctx: CPointer<EVP_MD_CTX>, msg: CPointer<Byte>, cnt: Int64): IntNative

foreign func EVP_DigestFinal_ex(ctx: CPointer<EVP_MD_CTX>, mdValue: CPointer<Byte>, mdLen: CPointer<UIntNative>): IntNative
