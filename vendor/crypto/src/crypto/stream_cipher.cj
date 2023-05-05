package crypto

// The interface stream ciphers conform to.
public interface StreamCipher <: Algorithm {
    func ProcessBytes(dst: Array<Byte>, src: Array<Byte>): Unit
    func reset(): Unit
}
