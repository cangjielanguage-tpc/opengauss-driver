package crypto

public interface AsymmetricBlockCipher <: Algorithm {
    // <summary>Initialise the cipher.</summary>    
    func Init(forEncryption: Bool, parameters: CipherParameters): Unit

    // <returns>The maximum size, in bytes, an input block may be.</returns>
    func GetInputBlockSize(): Int64

    // <returns>The maximum size, in bytes, an output block will be.</returns>
    func GetOutputBlockSize(): Int64

    // <summary>Process a block.</summary>
    func ProcessBlock(inBuf: Array<Byte>): Array<Byte>
}
