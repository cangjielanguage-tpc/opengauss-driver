package crypto.macs

from std import collection.*
import crypto.{Hash}

/**
 * hmac 算法
 * 算法参考文档： https://datatracker.ietf.org/doc/html/rfc2104
 * 基于： https://github.com/B-Con/crypto-algorithms
 */
public class HMac <: Hash {
    var ipadDigest: Hash
    var opadDigest: Hash
    var ipad: Array<Byte>
    var opad: Array<Byte>

    public init(h: () -> Hash, key: Array<Byte>) {
        ipadDigest = h()
        opadDigest = h()
        let blocksize = ipadDigest.blockSize
        ipad = Array<Byte>(blocksize, item: 0)
        opad = Array<Byte>(blocksize, item: 0)
        var tempKey = key
        if (key.size > blockSize) {
            opadDigest.update(key)
            tempKey = opadDigest.final()
        }
        tempKey.copyTo(ipad, 0, 0, tempKey.size)
        tempKey.copyTo(opad, 0, 0, tempKey.size)
        for (i in 0..ipad.size) {
            ipad[i] ^= 0x36
        }
        for (i in 0..opad.size) {
            opad[i] ^= 0x5c
        }
        ipadDigest.update(ipad)
    }
    public prop let AlgorithmName: String {
        get() {
            return ipadDigest.AlgorithmName + "/HMac"
        }
    }    
    public prop let size: Int64 {
        get() {
            return opadDigest.size
        }
    }
    public prop let blockSize: Int64 {
        get() {
            return ipadDigest.blockSize
        }
    }
    public func reset(): Unit {
        ipadDigest.reset()
        ipadDigest.update(ipad)
    }
    public func update(buffer: Array<Byte>): Unit {
        ipadDigest.update(buffer)
    }
    public func final(): Array<Byte> {
        let inn = ipadDigest.final()
        opadDigest.reset()
        opadDigest.update(opad)
        opadDigest.update(inn)
        return opadDigest.final()
    }
    public static func digest(h: () -> Hash, key: Array<Byte>, salt: Array<Byte>): Array<Byte> {
        var hmac = HMac(h, key)
        hmac.update(salt)
        return hmac.final()
    }
}
