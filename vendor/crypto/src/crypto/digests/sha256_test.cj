package crypto.digests

from encoding import hex.{toHexString}
from std import unittest.*
from std import unittest.testmacro.*

@Test
public class TestSHA256 {
    @TestCase
    func TestSha256_1(): Unit {
        var h = SHA256.new()
        h.update("abcd".toUtf8Array())
        h.update("e".toUtf8Array())
        let buf = h.final()
        @Assert("36bbe50ed96841d10443bcb670d6554f0a34b761be67ec9c4a8ad2c0c44ca42c", toHexString(buf))
    }
    @TestCase
    func TestSha256(): Unit {
        println(SHA256.digest("abcd"))
        var h = SHA256.new()
        h.update("abcd".toUtf8Array())
        var buf = h.final()
        @Assert("88d4266fd4e6338d13b845fcf289579d209c897823b9217da3e161936f031589", toHexString(buf))
        h.update("e".toUtf8Array())
        buf = h.final()
        @Assert("36bbe50ed96841d10443bcb670d6554f0a34b761be67ec9c4a8ad2c0c44ca42c", toHexString(buf))
        h.reset()
        h.update("e".toUtf8Array())
        buf = h.final()
        @Assert("3f79bb7b435b05321651daefd374cdc681dc06faa65e374e38337b88ca046dea", toHexString(buf))
    }
}
