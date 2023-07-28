package error

public enum Result<T> {
    Ok(T) | Err(Exception)

    public func is_ok(): Bool {
        match (this) {
            case Ok(v) => true
            case Err(v) => false
        }
    }

    public func is_err(): Bool {
        return !is_ok()
    }

    public func unwrap(): T {
        match (this) {
            case Ok(v) => return v
            case Err(v) => throw v
        }
    }

    public func unwrap_err(): Exception {
        match (this) {
            case Ok(v) => throw Exception("called `Result.unwrap_err()` on an `Ok` value")
            case Err(v) => v
        }
    }
}

extend Result<T> <: ToString where T <: ToString {
    public func toString(): String {
        match (this) {
            case Ok(v) => return v.toString()
            case Err(v) => return v.message
        }
    }
}
