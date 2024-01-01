package utils

from std import unittest.* //testfame
from std import unittest.testmacro.* //macro_Defintion

@Test
func test_partition(): Unit {
    var l = {
         =>
        let qry = "=myapp"
        let (n, _, v) = qry.partition(b'=')
        println("${n}, ${v}")
    }
    l()
    l = {
         =>
        let qry = "a=myapp"
        let (n, _, v) = qry.partition(b'=')
        println("${n}, ${v}")
    }
    l()
    l = {
         =>
        let qry = "target_session_attrs=a"
        let (n, _, v) = qry.partition(b'=')
        println("${n}, ${v}")
    }
    l()
}
