package crypto

public interface Mac <: Algorithm {
    prop let MacSize: Int64
    func Init(parameters: CipherParameters): Unit
    func update(input: Byte): Unit
    func update(input: Array<Byte>): Unit
    func final(): Array<Byte>
    func reset(): Unit
}
