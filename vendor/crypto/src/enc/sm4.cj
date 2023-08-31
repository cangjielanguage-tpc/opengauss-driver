package enc

/**
 * 国密算法SM4
 * SM4 无线局域网标准的分组数据算法。
 * 对称加密，密钥长度和分组长度均为128位。
 * 基于： https://github.com/gotoworld/hsd-cipher-sm
 */
public class SM4 {
    /* The bytes of SM4 algorithm block */
    public static let SM4_BLOCK_SIZE = 16

    /* The bytes of SM4 algorithm key */
    public static let SM4_KEY_SIZE = 16

    /* The rounds of SM4 algorithm */
    public static let SM4_ROUNDS = 32

    /* The bytes of SM4 algorithm subkey */
    public static let SM4_SUBKEY_SIZE = (SM4_ROUNDS * 4)

    /* The bytes of SM4 algorithm context */
    public static let SM4_CTX_SIZE = 128

    /* S-Box used by encrypt/decrypt function */
    private static let SBox: Array<UInt8> = [
        0xd6,
        0x90,
        0xe9,
        0xfe,
        0xcc,
        0xe1,
        0x3d,
        0xb7,
        0x16,
        0xb6,
        0x14,
        0xc2,
        0x28,
        0xfb,
        0x2c,
        0x05,
        0x2b,
        0x67,
        0x9a,
        0x76,
        0x2a,
        0xbe,
        0x04,
        0xc3,
        0xaa,
        0x44,
        0x13,
        0x26,
        0x49,
        0x86,
        0x06,
        0x99,
        0x9c,
        0x42,
        0x50,
        0xf4,
        0x91,
        0xef,
        0x98,
        0x7a,
        0x33,
        0x54,
        0x0b,
        0x43,
        0xed,
        0xcf,
        0xac,
        0x62,
        0xe4,
        0xb3,
        0x1c,
        0xa9,
        0xc9,
        0x08,
        0xe8,
        0x95,
        0x80,
        0xdf,
        0x94,
        0xfa,
        0x75,
        0x8f,
        0x3f,
        0xa6,
        0x47,
        0x07,
        0xa7,
        0xfc,
        0xf3,
        0x73,
        0x17,
        0xba,
        0x83,
        0x59,
        0x3c,
        0x19,
        0xe6,
        0x85,
        0x4f,
        0xa8,
        0x68,
        0x6b,
        0x81,
        0xb2,
        0x71,
        0x64,
        0xda,
        0x8b,
        0xf8,
        0xeb,
        0x0f,
        0x4b,
        0x70,
        0x56,
        0x9d,
        0x35,
        0x1e,
        0x24,
        0x0e,
        0x5e,
        0x63,
        0x58,
        0xd1,
        0xa2,
        0x25,
        0x22,
        0x7c,
        0x3b,
        0x01,
        0x21,
        0x78,
        0x87,
        0xd4,
        0x00,
        0x46,
        0x57,
        0x9f,
        0xd3,
        0x27,
        0x52,
        0x4c,
        0x36,
        0x02,
        0xe7,
        0xa0,
        0xc4,
        0xc8,
        0x9e,
        0xea,
        0xbf,
        0x8a,
        0xd2,
        0x40,
        0xc7,
        0x38,
        0xb5,
        0xa3,
        0xf7,
        0xf2,
        0xce,
        0xf9,
        0x61,
        0x15,
        0xa1,
        0xe0,
        0xae,
        0x5d,
        0xa4,
        0x9b,
        0x34,
        0x1a,
        0x55,
        0xad,
        0x93,
        0x32,
        0x30,
        0xf5,
        0x8c,
        0xb1,
        0xe3,
        0x1d,
        0xf6,
        0xe2,
        0x2e,
        0x82,
        0x66,
        0xca,
        0x60,
        0xc0,
        0x29,
        0x23,
        0xab,
        0x0d,
        0x53,
        0x4e,
        0x6f,
        0xd5,
        0xdb,
        0x37,
        0x45,
        0xde,
        0xfd,
        0x8e,
        0x2f,
        0x03,
        0xff,
        0x6a,
        0x72,
        0x6d,
        0x6c,
        0x5b,
        0x51,
        0x8d,
        0x1b,
        0xaf,
        0x92,
        0xbb,
        0xdd,
        0xbc,
        0x7f,
        0x11,
        0xd9,
        0x5c,
        0x41,
        0x1f,
        0x10,
        0x5a,
        0xd8,
        0x0a,
        0xc1,
        0x31,
        0x88,
        0xa5,
        0xcd,
        0x7b,
        0xbd,
        0x2d,
        0x74,
        0xd0,
        0x12,
        0xb8,
        0xe5,
        0xb4,
        0xb0,
        0x89,
        0x69,
        0x97,
        0x4a,
        0x0c,
        0x96,
        0x77,
        0x7e,
        0x65,
        0xb9,
        0xf1,
        0x09,
        0xc5,
        0x6e,
        0xc6,
        0x84,
        0x18,
        0xf0,
        0x7d,
        0xec,
        0x3a,
        0xdc,
        0x4d,
        0x20,
        0x79,
        0xee,
        0x5f,
        0x3e,
        0xd7,
        0xcb,
        0x39,
        0x48
    ]

    /* Const data used by key-expand function */
    private static let CK: Array<UInt32> = [
        0x00070E15,
        0x1C232A31,
        0x383F464D,
        0x545B6269,
        0x70777E85,
        0x8C939AA1,
        0xA8AFB6BD,
        0xC4CBD2D9,
        0xE0E7EEF5,
        0xFC030A11,
        0x181F262D,
        0x343B4249,
        0x50575E65,
        0x6C737A81,
        0x888F969D,
        0xA4ABB2B9,
        0xC0C7CED5,
        0xDCE3EAF1,
        0xF8FF060D,
        0x141B2229,
        0x30373E45,
        0x4C535A61,
        0x686F767D,
        0x848B9299,
        0xA0A7AEB5,
        0xBCC3CAD1,
        0xD8DFE6ED,
        0xF4FB0209,
        0x10171E25,
        0x2C333A41,
        0x484F565D,
        0x646B7279
    ]

    // Default initial vector of CBC mode.
    public static let DEFAULT_IV: Array<UInt8> = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

    /* Get 32-bit integer(x) from big endian bytes(b) */
    private static func getUInt32(b: Array<UInt8>, i: Int64): UInt32 {
        return (UInt32(b[i]) << 24) | (UInt32(b[i + 1]) << 16) | (UInt32(b[i + 2]) << 8) | (UInt32(b[i + 3]))
    }

    /* Put 32-bit integer(x) from big endian bytes(b) */
    private static func putUInt32(n: UInt32, b: Array<UInt8>, i: Int64): Unit {
        b[i] = UInt8((n >> 24) & 0xFF)
        b[i + 1] = UInt8((n >> 16) & 0xFF)
        b[i + 2] = UInt8((n >> 8) & 0xFF)
        b[i + 3] = UInt8((n) & 0xFF)
    }

    /* Rotate 32-bit integer(x) to left by (n) bits */
    private static func rol(value: UInt32, bits: UInt32): UInt32 {
        return UInt32(((value) << (bits)) | ((value) >> (32 - (bits))))
    }

    private static func byteSub(A: UInt32): UInt32 {
        (UInt32(SBox[Int64(((A) >> 24) & UInt32(0xFF))]) << 24) ^ (UInt32(SBox[Int64(((A) >> 16) & UInt32(0xFF))]) << 16) ^
            (UInt32(SBox[Int64(((A) >> 8) & UInt32(0xFF))]) << 8) ^ (UInt32(SBox[Int64((A) & UInt32(0xFF))]))
    }

    /******************************************************************************/
    
    /* The function of SM4 algorithm keyexpand part */
    private static func keyExpandRound(x0: UInt32, x1: UInt32, x2: UInt32, x3: UInt32, ck: UInt32, rk: UInt32): UInt32 {
        var mid = (x1) ^ (x2) ^ (x3) ^ (ck)
        var vx0 = x0
        mid = byteSub(mid)
        vx0 ^= (mid) ^ rol(mid, 13) ^ rol(mid, 23)
        return x0
    }

    /* The function of SM4 algorithm encrypt/decrypt part */
    private static func encryptAndDecryptRound(x0: UInt32, x1: UInt32, x2: UInt32, x3: UInt32, rk: UInt32): UInt32 {
        var mid = (x1) ^ (x2) ^ (x3) ^ (rk)
        var vx0 = x0
        mid = byteSub(mid)
        vx0 ^= (mid) ^ rol(mid, 2) ^ rol(mid, 10) ^ rol(mid, 18) ^ rol(mid, 24)
        return x0
    }

    /* SM4 algorithem's key expand function */
    public static func keyExpand(key: Array<UInt8>): Array<UInt32> {
        let subKey = Array<UInt32>(SM4_ROUNDS, item: 0)
        var x0: UInt32 = getUInt32(key, 0)
        var x1: UInt32 = getUInt32(key, 4)
        var x2: UInt32 = getUInt32(key, 8)
        var x3: UInt32 = getUInt32(key, 12)

        x0 ^= 0xa3b1bac6
        x1 ^= 0x56aa3350
        x2 ^= 0x677d9197
        x3 ^= 0xb27022dc

        for (r in 0..SM4_ROUNDS : 4) {
            x0 = keyExpandRound(x0, x1, x2, x3, CK[r + 0], subKey[r + 0])
            subKey[r + 0] = x0
            x1 = keyExpandRound(x1, x2, x3, x0, CK[r + 1], subKey[r + 1])
            subKey[r + 1] = x1
            x2 = keyExpandRound(x2, x3, x0, x1, CK[r + 2], subKey[r + 2])
            subKey[r + 2] = x2
            x3 = keyExpandRound(x3, x0, x1, x2, CK[r + 3], subKey[r + 3])
            subKey[r + 3] = x3
        }
        return subKey
    }

    /* SM4 algorithem's encrypt function */
    public static func encrypt(plaintext: Array<UInt8>, subKey: Array<UInt32>): Array<UInt8> {
        let cipher = Array<UInt8>(SM4_BLOCK_SIZE, item: 0)
        var x0: UInt32 = getUInt32(plaintext, 0)
        var x1: UInt32 = getUInt32(plaintext, 4)
        var x2: UInt32 = getUInt32(plaintext, 8)
        var x3: UInt32 = getUInt32(plaintext, 12)

        for (r in 0..SM4_ROUNDS : 4) {
            x0 = encryptAndDecryptRound(x0, x1, x2, x3, subKey[r + 0])
            x1 = encryptAndDecryptRound(x1, x2, x3, x0, subKey[r + 1])
            x2 = encryptAndDecryptRound(x2, x3, x0, x1, subKey[r + 2])
            x3 = encryptAndDecryptRound(x3, x0, x1, x2, subKey[r + 3])
        }

        putUInt32(x0, cipher, 12)
        putUInt32(x1, cipher, 8)
        putUInt32(x2, cipher, 4)
        putUInt32(x3, cipher, 0)
        return cipher
    }

    /* SM4 algorithem's decrypt function */
    public static func decrypt(cipher: Array<UInt8>, subKey: Array<UInt32>): Array<UInt8> {
        let plaintext = Array<UInt8>(SM4_BLOCK_SIZE, item: 0)
        var x0: UInt32 = getUInt32(cipher, 12)
        var x1: UInt32 = getUInt32(cipher, 8)
        var x2: UInt32 = getUInt32(cipher, 4)
        var x3: UInt32 = getUInt32(cipher, 0)

        for (r in 0..SM4_ROUNDS : 4) {
            x3 = encryptAndDecryptRound(x3, x0, x1, x2, subKey[SM4_ROUNDS - 1 - r])
            x2 = encryptAndDecryptRound(x2, x3, x0, x1, subKey[SM4_ROUNDS - 2 - r])
            x1 = encryptAndDecryptRound(x1, x2, x3, x0, subKey[SM4_ROUNDS - 3 - r])
            x0 = encryptAndDecryptRound(x0, x1, x2, x3, subKey[SM4_ROUNDS - 4 - r])
        }

        putUInt32(x0, plaintext, 0)
        putUInt32(x1, plaintext, 4)
        putUInt32(x2, plaintext, 8)
        putUInt32(x3, plaintext, 12)
        return plaintext
    }

    public static func encryptInECBMode(plaintext: Array<UInt8>, key: Array<UInt8>): Array<UInt8> {
        let plaintextLen = plaintext.size
        let paddedBlock = Array<UInt8>(SM4_BLOCK_SIZE, item: 0);
        let inputBlocks = plaintextLen / SM4_BLOCK_SIZE

        // M2 padding.
        // TODO: should be configurable?
        var positionOfLastByte = (plaintextLen % SM4_BLOCK_SIZE)
        for (i in 0..positionOfLastByte) {
            paddedBlock[i] = plaintext[inputBlocks * SM4_BLOCK_SIZE + i]
        }
        paddedBlock[positionOfLastByte] = 0x80
        positionOfLastByte++
        while (positionOfLastByte < SM4_BLOCK_SIZE) {
            paddedBlock[positionOfLastByte] = 0x00
            positionOfLastByte++
        }

        let allBlocks = inputBlocks + 1
        let cipher = Array<UInt8>(allBlocks * SM4_BLOCK_SIZE, item: 0)
        let subKey = keyExpand(key)
        for (i in 0..allBlocks) {
            var block: Array<UInt8>

            // The last block is padded block.
            if (i == allBlocks - 1) {
                block = paddedBlock
            } else {
                block = plaintext[i * SM4_BLOCK_SIZE..i * SM4_BLOCK_SIZE + SM4_BLOCK_SIZE]
            }
            let blockCipher = encrypt(block, subKey)
            blockCipher.copyTo(cipher, 0, i * SM4_BLOCK_SIZE, SM4_BLOCK_SIZE)
        }
        return cipher
    }

    public static func decryptInECBMode(cipher: Array<UInt8>, key: Array<UInt8>): Array<UInt8> {
        let cipherLen = cipher.size
        let blocks = cipherLen / SM4_BLOCK_SIZE

        let subKey = keyExpand(key)

        // The last block is padded block.
        let paddedBlock = cipher[(blocks - 1) * SM4_BLOCK_SIZE..blocks * SM4_BLOCK_SIZE]
        let paddedPlaintext = decrypt(paddedBlock, subKey)
        var positionOfLastByte = SM4_BLOCK_SIZE - 1
        while (paddedPlaintext[positionOfLastByte] != 0x80) {
            positionOfLastByte--
        }

        // Now we know how long the plaintext is.
        let plaintextLen = (blocks - 1) * SM4_BLOCK_SIZE + positionOfLastByte
        let plaintext = Array<UInt8>(plaintextLen, item: 0)
        paddedPlaintext.copyTo(plaintext, 0, (blocks - 1) * SM4_BLOCK_SIZE, positionOfLastByte)

        for (i in 0..blocks - 1) {
            let block = cipher[i * SM4_BLOCK_SIZE..i * SM4_BLOCK_SIZE + SM4_BLOCK_SIZE]
            let blockPlaintext = decrypt(block, subKey)
            blockPlaintext.copyTo(plaintext, 0, i * SM4_BLOCK_SIZE, SM4_BLOCK_SIZE)
        }

        return plaintext
    }

    public static func encryptInCBCMode(plaintext: Array<UInt8>, key: Array<UInt8>, iv!: Option<Array<UInt8>> = None): Array<UInt8> {
        let plaintextLen = plaintext.size
        let paddedBlock = Array<UInt8>(SM4_BLOCK_SIZE, item: 0);
        let inputBlocks = plaintextLen / SM4_BLOCK_SIZE

        // M2 padding.
        // TODO: should be configurable?
        var positionOfLastByte = (plaintextLen % SM4_BLOCK_SIZE)
        for (i in 0..positionOfLastByte) {
            paddedBlock[i] = plaintext[inputBlocks * SM4_BLOCK_SIZE + i]
        }
        paddedBlock[positionOfLastByte] = 0x80
        positionOfLastByte++
        while (positionOfLastByte < SM4_BLOCK_SIZE) {
            paddedBlock[positionOfLastByte] = 0x00
            positionOfLastByte++
        }

        var prevIV = match (iv) {
            case None => DEFAULT_IV
            case Some(value) => value
        }
        let subKey = keyExpand(key)
        let allBlocks = inputBlocks + 1
        let cipher = Array<UInt8>(allBlocks * SM4_BLOCK_SIZE, item: 0)
        for (i in 0..allBlocks) {
            var block: Array<UInt8>

            // The last block is padded block.
            if (i == allBlocks - 1) {
                block = paddedBlock
            } else {
                block = plaintext[i * SM4_BLOCK_SIZE..i * SM4_BLOCK_SIZE + SM4_BLOCK_SIZE]
            }
            for (j in 0..SM4_BLOCK_SIZE) {
                block[j] = block[j] ^ prevIV[j]
            }
            let blockCipher = encrypt(block, subKey)
            blockCipher.copyTo(cipher, 0, i * SM4_BLOCK_SIZE, SM4_BLOCK_SIZE)

            // Set IV to previous block cipher.
            prevIV = blockCipher
        }

        return cipher
    }

    public static func decryptInCBCMode(cipher: Array<UInt8>, key: Array<UInt8>, iv!: Option<Array<UInt8>> = None): Array<UInt8> {
        let cipherLen = cipher.size
        let blocks = cipherLen / SM4_BLOCK_SIZE

        // The last block is padded block.
        let subKey = keyExpand(key)
        let plaintext = Array<UInt8>(cipherLen, item: 0)

        var prevIV = match (iv) {
            case None => DEFAULT_IV
            case Some(value) => value
        }
        for (i in 0..blocks) {
            let block = cipher[i * SM4_BLOCK_SIZE..i * SM4_BLOCK_SIZE + SM4_BLOCK_SIZE]
            let blockPlaintext = decrypt(block, subKey)
            for (j in 0..SM4_BLOCK_SIZE) {
                blockPlaintext[j] = blockPlaintext[j] ^ prevIV[j]
            }
            blockPlaintext.copyTo(plaintext, 0, i * SM4_BLOCK_SIZE, SM4_BLOCK_SIZE)

            // Set IV to previous block cipher.
            prevIV = block
        }

        // Remove padding.
        var positionOfLastByte = plaintext.size - 1
        while (plaintext[positionOfLastByte] != 0x80) {
            positionOfLastByte--
        }

        // Now we know how long the plaintext is.
        return plaintext[0..positionOfLastByte]
    }

    public static func cmac(data: Array<UInt8>, key: Array<UInt8>, iv!: Option<Array<UInt8>> = None): Array<UInt8> {
        let dataLen = data.size
        let paddedBlock = Array<UInt8>(SM4_BLOCK_SIZE, item: 0);
        let inputBlocks = dataLen / SM4_BLOCK_SIZE

        // M2 padding.
        // TODO: should be configurable?
        var positionOfLastByte = (dataLen % SM4_BLOCK_SIZE)
        for (i in 0..positionOfLastByte) {
            paddedBlock[i] = data[inputBlocks * SM4_BLOCK_SIZE + i]
        }
        paddedBlock[positionOfLastByte] = 0x80
        positionOfLastByte++
        while (positionOfLastByte < SM4_BLOCK_SIZE) {
            paddedBlock[positionOfLastByte] = 0x00
            positionOfLastByte++
        }

        var mac = match (iv) {
            case None => DEFAULT_IV
            case Some(value) => value
        }

        let subKey = keyExpand(key)
        let allBlocks = inputBlocks + 1
        for (i in 0..allBlocks) {
            var block: Array<UInt8>

            // The last block is padded block.
            if (i == allBlocks - 1) {
                block = paddedBlock
            } else {
                block = data[i * SM4_BLOCK_SIZE..i * SM4_BLOCK_SIZE + SM4_BLOCK_SIZE]
            }
            for (j in 0..SM4_BLOCK_SIZE) {
                mac[j] ^= block[j]
            }
            mac = encrypt(mac, subKey)
        }

        return mac
    }
}
