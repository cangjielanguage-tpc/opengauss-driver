package core.math

from numeric import bigint.*

// TODO: These implementations are naive and there are some optimized algorithms
// to do these, we should use them in the future.
public interface ExtendBigInt {}

extend BigInt <: ExtendBigInt {
    // Extended Euclidean algorithm.
    public func xgcd(n: BigInt): (BigInt, BigInt, BigInt) {
        var a = this.abs()
        var b: BigInt = n.abs()
        if (a.isNegative() || b.isNegative()) {
            return (BigInt(0), BigInt(0), BigInt(0))
        }
        var temp: BigInt
        var q: BigInt
        var x1: BigInt = BigInt(1)
        var y1: BigInt = BigInt(0)
        var x2: BigInt = BigInt(0)
        var y2: BigInt = BigInt(1)
        while (b != BigInt(0)) {
            q = a / b
            temp = x2
            x2 = x1 - q * x2
            x1 = temp
            temp = y2
            y2 = y1 - q * y2
            y1 = temp
            temp = b
            b = a % b
            a = temp
        }
        return (a, x1, y1)
    }

    // Calculate this ^ b % n.
    public func modPow(b: BigInt, n: BigInt): BigInt {
        var a = this
        var tb: BigInt = b
        var result: BigInt = BigInt(1)
        a = a % n
        while (tb != BigInt(0)) {
            if (tb.testBit(0)) {
                result = result * a % n
            }
            a = a * a % n
            tb = tb.shiftRight(1)
        }
        return result
    }

    // Calculate the modular multiplicative inverse of this under modulus n.
    public func modInverse(n: BigInt): BigInt {
        var x: BigInt = this.xgcd(n)[1]
        if (x < BigInt(0)) {
            x = x + n
        }
        return x
    }

    // Is this coprime with n?
    public func coprime(n: BigInt): Bool {
        return BigInt.gcd(this, n) == BigInt(1)
    }

    // Test the pos-th bit.
    public func testBit(pos: UInt64): Bool {
        let index = Int64(pos >> 5)
        let (digits, _) = getDigits()

        if (index >= digits.size) {
            return false
        }
        let offset = UInt32(pos & 0x1F)
        return (digits[index] & (1 << offset)) != 0
    }
}
