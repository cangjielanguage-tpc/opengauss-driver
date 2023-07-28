package sema

from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import time.*

@Test
public class TestSemaphore {
    @TestCase
    func testsema2(): Unit {
        let ticket_sum = 10
        let tickets = Queue<Int64>(ticket_sum)
        for (i in 0..10) {
            tickets.put(i + 1)
        }
        let sema = Semaphore(4)
        let list = ArrayList<Future<Unit>>()

        for (i in 0..4) {
            let fut = spawn {
                 => sell_ticket2(i + 1, sema, tickets)
            }
            list.append(fut)
        }
        for (fut in list) {
            fut.get()
        }
    }

    func sell_ticket2(id: Int64, sema: Semaphore, tickets: Queue<Int64>) {
        println("cur id is ${id}")
        while (true) {
            var flag = sema.acquire(1, Duration.second)
            match (flag) {
                case Some(v) =>
                    if (tickets.size > 0) {
                        let no = tickets.get() ?? 0
                        sleep(Duration.second)
                        println("${id} sell tickno ${no}")
                        sema.release(1)
                    } else {
                        sema.release(1)
                        break
                    }

                case None => break
            }
        }
    }
}
