package hash

from std import collection.*
from std import sync.*
from std import io.*

// Hash interface
public interface Hash {
    // 生成的摘要信息长度，单位字节
    prop let size: Int64

    // hash块长度，单位字节
    prop let blockSize: Int64

    // 使用给定的buffer更新hash对象
    mut func update(buffer: Array<Byte>): Unit

    // 返回生成的hash值，本方法不会修改hash对象，调用final方法后，可以继续调用update方法
    mut func final(): Array<Byte>

    // 重置hash对象到初始状态
    mut func reset(): Unit

    // 使用给定的InputStream更新hash对象，该函数提供默认实现。
    mut func update(input: InputStream): Unit {
        let buf = Array<Byte>(32 * 1024, item: 0)
        while (true) {
            let len = input.read(buf)
            if (len > 0) {
                update(buf[0..len])
            } else {
                break
            }
        }
    }
}
