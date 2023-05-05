package crypto

public struct NameValuePair {
    let name: String
    let value: String
    public init(name: String, value: String) {
        this.name = name
        this.value = value
    }
}
