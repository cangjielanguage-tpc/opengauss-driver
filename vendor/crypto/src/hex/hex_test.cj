package hex

from std import collection.*
from std import unittest.*
from std import unittest.testmacro.*

struct encDecTest {
    let enc: String
    let dec: Array<Byte>
    init(enc: String, dec: Array<Byte>) {
        this.enc = enc
        this.dec = dec
    }
}

var encDecTests: Array<encDecTest> = [
    encDecTest("", []),
    encDecTest("0001020304050607", [0, 1, 2, 3, 4, 5, 6, 7]),
    encDecTest("08090a0b0c0d0e0f", [8, 9, 10, 11, 12, 13, 14, 15]),
    encDecTest(
        "f0f1f2f3f4f5f6f7",
        [0xf0, 0xf1, 0xf2, 0xf3, 0xf4, 0xf5, 0xf6, 0xf7]
    ),
    encDecTest(
        "f8f9fafbfcfdfeff",
        [0xf8, 0xf9, 0xfa, 0xfb, 0xfc, 0xfd, 0xfe, 0xff]
    ),
    encDecTest("67", [b'g']),
    encDecTest("e3a1", [0xe3, 0xa1])
]

@Test
func TestEncode(): Unit {
    for (i in 0..encDecTests.size) {
        let test = encDecTests[i]
        let dst = Array<Byte>(encodedLen(test.dec.size), item: 0)
        let n = encode(dst, test.dec)

        if (n != dst.size) {
            eprintln("${i}: bad return value: got: ${n} want:${dst.size}")
        }
        if (String.fromUtf8(dst) != test.enc) {
            eprintln("${i}: got: ${dst} want: ${test.enc}")
        }
        @Assert(n, dst.size)
        @Assert(String.fromUtf8(dst), test.enc)
    }
}

@Test
func TestDecode(): Unit {
    // Case for decoding uppercase hex characters, since
    // Encode always uses lowercase.
    let decTests = ArrayList<encDecTest>(encDecTests)
    decTests.append(encDecTest("F8F9FAFBFCFDFEFF", [0xf8, 0xf9, 0xfa, 0xfb, 0xfc, 0xfd, 0xfe, 0xff]))

    for (i in 0..decTests.size) {
        let test = decTests[i]
        let dst = Array<Byte>(decodedLen(test.enc.size), item: 0)
        try {
            let n = decode(dst, test.enc.toUtf8Array())
            @Assert(n, dst.size)
        } catch (e: Exception) {
            e.printStackTrace()
        }

        if (dst != test.dec) {
            eprintln("${i}: got: ${dst} want: ${test.dec}")
        }
        @Assert(dst, test.dec)
    }
}
