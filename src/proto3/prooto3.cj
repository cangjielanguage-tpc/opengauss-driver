package proto3

public interface Message {
    func decode(data: Array<UInt8>):Unit
    func encode(dest: Array<UInt8>): Array<UInt8>
}

