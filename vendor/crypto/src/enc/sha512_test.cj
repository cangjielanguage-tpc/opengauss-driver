package enc

from encoding import hex.toHexString
from std import unittest.*
from std import unittest.testmacro.*

@Test
public class TestSHA512 {
    @TestCase
    func TestSha512_1(): Unit {
        var h = SHA512.new()
        h.update("abcd".toUtf8Array())
        h.update("e".toUtf8Array())
        let buf = h.final()
        @Assert("878ae65a92e86cac011a570d4c30a7eaec442b85ce8eca0c2952b5e3cc0628c2e79d889ad4d5c7c626986d452dd86374b6ffaa7cd8b67665bef2289a5c70b0a1", toHexString(buf))
    }
    @TestCase
    func TestSha512(): Unit {
        var h = SHA512.new()
        h.update("abcd".toUtf8Array())
        var buf = h.final()
        @Assert("d8022f2060ad6efd297ab73dcc5355c9b214054b0d1776a136a669d26a7d3b14f73aa0d0ebff19ee333368f0164b6419a96da49e3e481753e7e96b716bdccb6f", toHexString(buf))
        h.update("e".toUtf8Array())
        buf = h.final()
        @Assert("878ae65a92e86cac011a570d4c30a7eaec442b85ce8eca0c2952b5e3cc0628c2e79d889ad4d5c7c626986d452dd86374b6ffaa7cd8b67665bef2289a5c70b0a1", toHexString(buf))
        h.reset()
        h.update("a".toUtf8Array())
        buf = h.final()
        @Assert("1f40fc92da241694750979ee6cf582f2d5d7d28e18335de05abc54d0560e0f5302860c652bf08d560252aa5e74210546f369fbbbce8c12cfc7957b2652fe9a75", toHexString(buf))
    }    
}
