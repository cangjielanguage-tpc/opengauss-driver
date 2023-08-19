package crypto.macs

from encoding import hex.{toHexString}
from std import unittest.*
from std import unittest.testmacro.*

from zuchongzhi import crypto.digests.{SHA1, SHA256, MD5}

type testTuple = (Array<Byte>, Array<Byte>, String)

let hmacMD5TestTuples: Array<testTuple> = [
    (b"pwd", b"sdfsdfsssssssssssssssssssssss5645645sd", "8905aa7d0393bfb81de4ffb812ff06c2"),
    (b"mysecret", b"data", "33c9cc7c3227c0564528acd37a164f63")
]
let hmacSHA1TestTuples = [
    (b"pwd", b"sdfsdfsssssssssssssssssssssss5645645sd", "6b25472e6dbd0fac8064bf59647ba60316bf9fd0"),
    (b"mysecret", b"data", "5aca331077bb9bd22bf2fa58b064839628e8a32c")
]
let hmacSHA256TestTuples = [
    (b"pwd", b"sdfsdfsssssssssssssssssssssss5645645sd", "d67053871fc406accaf1821e3d2ec930b4099865bce0502a652304793e7f442a"),
    (b"mysecret", b"data", "2dce505d96a53c5768052ee90f3df2055657518dad489160df9913f66042e160")
]


@Test
public class TestHMAC {
    func testHash(h: () -> Hash, tuples: Array<testTuple>) {
        for (v in  tuples) {
            let hmac = HMac(h, v[0])
            hmac.update(v[1])
            @Assert(toHexString(hmac.final()), v[2])
        }
    }
    @TestCase
    func testHMACSHA1(): Unit {
        testHash(SHA1.new, hmacSHA1TestTuples)
    }
    @TestCase
    func testHMACSHA256(): Unit {
        testHash(SHA256.new, hmacSHA256TestTuples)
    }
    @TestCase
    func testHMACMD5(): Unit {
        testHash(MD5.new, hmacMD5TestTuples)
    }        
}
