package crypto.modes

import crypto.*

// Mode for linking blocks.
public enum BlockCipherModeEnum {
    |ECB // Electronic Code Book Mode.
    |CBC // Cipher Block Chaining Mode.
    |OFB // Output Feed Back Mode.
    |CFB // Cipher Feed Back Mode.
    |CTR // Counter Mode.
    |CCM // Counter with CBC-MAC mode.
    |GCM // Glaois Counter Mode.
}

public interface BlockCipherMode <: BlockCipher {
    // Return the <code cref="BlockCipher"/> underlying this cipher mode.
    prop let UnderlyingCipher: BlockCipher

    // Indicates whether this cipher mode can handle partial blocks.
    prop let IsPartialBlockOkay: Bool

    // Reset the cipher mode to the same state as it was after the last init (if there was one).
    func reset(): Unit
}
