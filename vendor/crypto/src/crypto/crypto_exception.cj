package crypto

public class CryptoException <: Exception {
    public init() {
        super()
    }

    public init(message: String) {
        super(message)
    }

    public override func getClassName(): String {
        return "CryptoException"
    }    
}
