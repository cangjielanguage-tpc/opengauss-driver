package enc

from std import unittest.*
from std import unittest.testmacro.*

@Test
public class TestRC4 {
    @TestCase
    func TestRC4Key(): Unit {
        var rc4 = RC4.new("Key".toUtf8Array())
        let buf1 = Array<UInt8>(10, {i => 0})
        rc4.generateStream(buf1)
        @Assert(Array<UInt8>([0xEB, 0x9F, 0x77, 0x81, 0xB7, 0x34, 0xCA, 0x72, 0xA7, 0x19]), buf1)

        rc4 = RC4.new("Wiki".toUtf8Array())
        let buf2 = Array<UInt8>(6, {i => 0})
        rc4.generateStream(buf2)
        @Assert(Array<UInt8>([0x60, 0x44, 0xdb, 0x6d, 0x41, 0xb7]), buf2)

        rc4 = RC4.new("Secret".toUtf8Array())
        let buf3 = Array<UInt8>(8, {i => 0})
        rc4.generateStream(buf3)
        @Assert(Array<UInt8>([0x04, 0xd4, 0x6b, 0x05, 0x3c, 0xa8, 0x7b, 0x59]), buf3)
    }
}
