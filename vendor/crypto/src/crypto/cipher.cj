package crypto

public enum CipherDirection {
    // for encrypting
    | Encode
    // for decrypting
    | Decode
}

public interface Algorithm {
    prop let AlgorithmName: String
}

// Base interface for a ciphers that do not require data to be block aligned.
// Note: In cases where the underlying algorithm is block based, these ciphers may add or remove padding as needed.
public interface Cipher <: Algorithm & Clonable<Cipher> {

    // Gets the stream for reading data processed.
    prop let InputStream: io.InputStream

    // Gets the stream for writing data to be processed.
    prop let OutputStream: io.OutputStream
    
    // Return the size of the output buffer required for a Write() plus a
    // close() with the write() being passed inputLen bytes.
    func GetMaxOutputSize(inputLen: Int64): Int64

    // Return the size of the output buffer required for a write() with the write() being
    /// passed inputLen bytes and just updating the cipher output.
    func GetUpdateOutputSize(inputLen: Int64): Int64
}
