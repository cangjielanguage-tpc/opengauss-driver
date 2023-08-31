package kdf

from encoding import hex.toHexString
from std import unittest.*
from std import unittest.testmacro.*
from zuchongzhi import crypto.digests.{SHA1, SHA256, SHA512, MD5}

type testVector = (Array<Byte>, Array<Byte>, Int64, Array<Byte>)

var sha1TestVectors: Array<testVector> = [
    (b"password", b"salt", 1, [
            0x0c,
            0x60,
            0xc8,
            0x0f,
            0x96,
            0x1f,
            0x0e,
            0x71,
            0xf3,
            0xa9,
            0xb5,
            0x24,
            0xaf,
            0x60,
            0x12,
            0x06,
            0x2f,
            0xe0,
            0x37,
            0xa6
        ]),
    (b"password", b"salt", 2, [
            0xea,
            0x6c,
            0x01,
            0x4d,
            0xc7,
            0x2d,
            0x6f,
            0x8c,
            0xcd,
            0x1e,
            0xd9,
            0x2a,
            0xce,
            0x1d,
            0x41,
            0xf0,
            0xd8,
            0xde,
            0x89,
            0x57
        ]),
    (b"password", b"salt", 4096, [
            0x4b,
            0x00,
            0x79,
            0x01,
            0xb7,
            0x65,
            0x48,
            0x9a,
            0xbe,
            0xad,
            0x49,
            0xd9,
            0x26,
            0xf7,
            0x21,
            0xd0,
            0x65,
            0xa4,
            0x29,
            0xc1
        ]),
    (b"passwordPASSWORDpassword", b"saltSALTsaltSALTsaltSALTsaltSALTsalt", 4096, [
            0x3d,
            0x2e,
            0xec,
            0x4f,
            0xe4,
            0x1c,
            0x84,
            0x9b,
            0x80,
            0xc8,
            0xd8,
            0x36,
            0x62,
            0xc0,
            0xe4,
            0x4a,
            0x8b,
            0x29,
            0x1a,
            0x96,
            0x4c,
            0xf2,
            0xf0,
            0x70,
            0x38
        ]),
    (b"pass\u{00}word", b"sa\u{00}lt", 4096, [
            0x56,
            0xfa,
            0x6a,
            0xa7,
            0x55,
            0x48,
            0x09,
            0x9d,
            0xcc,
            0x37,
            0xd7,
            0xf0,
            0x34,
            0x25,
            0xe0,
            0xc3
        ])
]

var sha256TestVectors: Array<testVector> = [
    (b"password", b"salt", 1, [
            0x12,
            0x0f,
            0xb6,
            0xcf,
            0xfc,
            0xf8,
            0xb3,
            0x2c,
            0x43,
            0xe7,
            0x22,
            0x52,
            0x56,
            0xc4,
            0xf8,
            0x37,
            0xa8,
            0x65,
            0x48,
            0xc9
        ]),
    (b"password", b"salt", 2, [
            0xae,
            0x4d,
            0x0c,
            0x95,
            0xaf,
            0x6b,
            0x46,
            0xd3,
            0x2d,
            0x0a,
            0xdf,
            0xf9,
            0x28,
            0xf0,
            0x6d,
            0xd0,
            0x2a,
            0x30,
            0x3f,
            0x8e
        ]),
    (b"password", b"salt", 4096, [
            0xc5,
            0xe4,
            0x78,
            0xd5,
            0x92,
            0x88,
            0xc8,
            0x41,
            0xaa,
            0x53,
            0x0d,
            0xb6,
            0x84,
            0x5c,
            0x4c,
            0x8d,
            0x96,
            0x28,
            0x93,
            0xa0
        ])
]

@Test
public class TestPBKDF2 {
    func testHash(h: () -> Hash, hashName: String, vectors: Array<testVector>) {
        for (v in vectors) {
            let o = PBKDF2.key(v[0], v[1], v[2], v[3].size, h)
            @Assert(o, v[3])
        }
    }

    @TestCase
    func TestWithHMACSHA1(): Unit {
        testHash(SHA1.new, "SHA1", sha1TestVectors)
    }

    @TestCase
    func TestWithHMACSHA256(): Unit {
        testHash(SHA256.new, "SHA256", sha256TestVectors)
    }
}
