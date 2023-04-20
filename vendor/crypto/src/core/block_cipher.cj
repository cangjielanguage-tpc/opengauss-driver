package core

// Mode for linking blocks.
public enum BlockCipherMode {
    |ECB // Electronic Code Book Mode.
    |CBC // Cipher Block Chaining Mode.
    |OFB // Output Feed Back Mode.
    |CFB // Cipher Feed Back Mode.
    |CTR // Counter Mode.
    |CCM // Counter with CBC-MAC mode.
    |GCM // Glaois Counter Mode.
}

// Padding methods to pad last block.
public enum BlockCipherPadding {
    |PKCS5 // Defined in PKCS#5.
    |PKCS7 // Defined in PKCS#7.
    |ISO7816 // Defined in ISO/IEC 7816-4.
    |ANSIX923 // Defined in ANSI X9.23.
}
