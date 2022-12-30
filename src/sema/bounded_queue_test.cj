package sema

from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*

@Test
public class TestBoundedQueue {
    @TestCase
    func sema1(): Unit {
        var ticket_sum = 10
        let sema = BoundedQueue<Int64>(ticket_sum)
        let list = ArrayList<Future<Unit>>()
        for (i in 0..ticket_sum) {
            sema.put(i + 1)
        }
        for (i in 0..4) {
            let fut = spawn {
                 => sell_ticket(i + 1, sema)
            }
            list.append(fut)
        }
        for (fut in list) {
            fut.getResult()
        }
    }

    func sell_ticket(id: Int64, sema: BoundedQueue<Int64>) {
        println("cur id is ${id}")

        while (true) {
            var flag = sema.get(1000 * 1000 * 1000)
            match (flag) {
                case Some(v) =>
                    sleep(1000 * 1000 * 1000)
                    println("${id} sell tickno ${v}")
                case None => break
            }
        }
    }
}
