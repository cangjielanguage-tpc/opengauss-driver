package error

public enum Result<T> {
    Ok(T) | Err(Exception)

    public func getOrThrow(): T {
        match (this) {
            case Ok(v) => return v
            case Err(v) => throw v
        }
    }
    public func getOrThrow(exception: () -> Exception): T {
        match (this) {
            case Ok(v) => return v
            case Err(v) => throw exception()
        }
    }
    public func getOrDefault(other: () -> T): T {
        match (this) {
            case Ok(v) => return v
            case Err(v) => return other()
        }
    }
}

extend Result<T> <: ToString where T <: ToString {
    public func toString(): String {
        match (this) {
            case Ok(v) => return ""
            case Err(v) => return v.message
        }
    }
}
