package crypto

from std import io.*

/// Base interface for cipher builders.
public interface CipherBuilder {
    /// Return the algorithm and parameter details associated with any cipher built.
    prop let AlgorithmDetails: Object

    /// Return the maximum output size that a given input will produce.
    func GetMaxOutputSize(inputLen: Int64): Int64

    /// Build a cipher that operates on the passed in stream.
    func BuildCipher(input: InputStream, output: OutputStream): Cipher
}

// A cipher builder that can also return the key it was initialized with.
public interface CipherBuilderWithKey <: CipherBuilder {
    // Return the key we were initialized with.
    prop let key: CipherParameters
}
