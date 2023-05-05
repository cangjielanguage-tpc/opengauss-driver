package crypto.modes

public interface IAeadBlockCipher <: AeadCipher & BlockCipher {
    prop let blockSize: Int64
    prop let UnderlyingCipher: BlockCipher
}
