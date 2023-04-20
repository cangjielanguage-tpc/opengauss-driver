package api

public class CryptoException <: Exception {
    public init() {
        super()
    }

    public init(message: String) {
        super(message)
    }
}
