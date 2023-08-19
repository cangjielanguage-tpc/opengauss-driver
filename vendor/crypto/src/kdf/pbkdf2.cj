package kdf

import crypto.Hash
import crypto.macs.HMac
import bits.copy

// PBKDF2 password salt algorithm
public class PBKDF2 {
    public static func key(password: Array<Byte>, salt: Array<Byte>, iter: Int64, keyLen: Int64, h: () -> Hash): Array<Byte> {
        let prf = HMac(h, password)
        let hashLen = prf.size
        let numBlocks = (keyLen + hashLen - 1) / hashLen

        let dk = Array<Byte>(numBlocks * hashLen, item: 0)
        var ndk = 0
        var U = Array<Byte>(hashLen, item: 0)
        for (block in 1..=numBlocks) {
            prf.reset()
            prf.update(salt)
            prf.update(UInt32(block).to_be_bytes())
            ndk += copy(dk[ndk..], prf.final())
            let T = dk[(ndk - hashLen)..ndk]
            copy(U, T)
            for (_ in 2..=iter) {
                prf.reset()
                prf.update(U)
                U = U[0..0]
                U = prf.final()
                for (x in 0..U.size) {
                    T[x] ^= U[x]
                }
            }
        }
        return dk[0..keyLen]
    }
}

extend UInt32 {
    func to_be_bytes(): Array<UInt8> {
        var dst = Array<UInt8>(4, item: 0)
        dst[0] = UInt8(this >> 24)
        dst[1] = UInt8(this >> 16)
        dst[2] = UInt8(this >> 8)
        dst[3] = UInt8(this)
        return dst
    }
}
