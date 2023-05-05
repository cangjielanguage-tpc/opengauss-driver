package crypto.padding

from crypto import crypto.*

// Padding methods to pad last block.
public enum BlockCipherPaddingEnum {
    |PKCS5 // Defined in PKCS#5.
    |PKCS7 // Defined in PKCS#7.
    |ISO7816 // Defined in ISO/IEC 7816-4.
    |ANSIX923 // Defined in ANSI X9.23.
}

/// <summary>Block cipher padders are expected to conform to this interface.</summary>
public interface IBlockCipherPadding {
    /// <summary>Initialise the padder.</summary>
    /// <param name="random">A source of randomness, if any required.</param>
    func Init(random: SecureRandom): Unit

    /// <summary>The name of the algorithm this padder implements.</summary>
    prop let PaddingName: String

    /// <summary>Add padding to the passed in block.</summary>
    /// <param name="input">the block to add padding to.</param>
    /// <param name="inOff">the offset into the block the padding is to start at.</param>
    /// <returns>the number of bytes of padding added.</returns>
    func AddPadding(input: Array<Byte>, inOff: Int64): Int64

    /// <summary>Determine the length of padding present in the passed in block.</summary>
    /// <param name="input">the block to check padding for.</param>
    /// <returns>the number of bytes of padding present.</returns>
    func PadCount(input: Array<Byte>): Int64
}
