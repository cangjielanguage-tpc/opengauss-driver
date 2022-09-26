package proto3

from std import collection.*

public class StartupMessage <: Message {
    var protocolVersion: UInt32 = 196608
    var parameters: HashMap<String, String>
    public init() {
        parameters = HashMap<String, String>()
    }
    public func decode(data: Array<UInt8>):Unit {
        
    }
    public func encode(dest: Array<UInt8>): Array<UInt8> {
        return Array<UInt8>()
    }
}