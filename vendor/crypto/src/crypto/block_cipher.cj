package crypto

// Base interface for a symmetric key block cipher.
public interface BlockCipher <: Algorithm {
    // 分组加密的块大小
    prop let blockSize: Int64

    func Init(cidir: CipherDirection, parameters: CipherParameters): Unit

    /// <summary>Process a block.</summary>
    /// <param name="input">The input block as a span.</param>
    /// <param name="output">The output span.</param>
    /// <exception cref="DataLengthException">If input block is wrong size, or output array too small.</exception>
    /// <returns>The number of bytes processed and produced.</returns>
    func ProcessBlock(inBuf: Array<Byte>, outBuf: Array<Byte>): Int64
}
