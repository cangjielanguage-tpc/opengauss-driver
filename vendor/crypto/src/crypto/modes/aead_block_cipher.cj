package crypto.modes

public interface IAeadBlockCipher <: AeadCipher & BlockCipher {
    prop blockSize: Int64
    prop UnderlyingCipher: BlockCipher
}
