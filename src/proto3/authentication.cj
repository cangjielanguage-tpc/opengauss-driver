package proto3

import num.*

public enum AuthCode {
    | OK
    | KERBEROSV4
    | KERBEROSV5
    | CLEARTEXT_PASSWORD
    | CRYPT
    | MD5_PASSWORD
    | SCM_CREDENTIAL
    | GSS
    | GSS_CONTINUE
    | SSPI
    | SASL
    | SASL_CONTINUE
    | SASL_FINAL
    | SHA256
    | MD5_SHA256
    | SM3

    public static func of(v: Int32): AuthCode {
        match (v) {
            case 0 => OK
            case 1 => KERBEROSV4
            case 2 => KERBEROSV5
            case 3 => CLEARTEXT_PASSWORD
            case 4 => CRYPT
            case 5 => MD5_PASSWORD
            case 6 => SCM_CREDENTIAL
            case 7 => GSS
            case 8 => GSS_CONTINUE
            case 9 => SSPI
            case 10 => SASL
            case 11 => SASL_CONTINUE
            case 12 => SASL_FINAL
            case _ => CRYPT
        }
    }

    public func value(): Int32 {
        match (this) {
            case OK => 0
            case KERBEROSV4 => 1
            case KERBEROSV5 => 2
            case CLEARTEXT_PASSWORD => 3
            case CRYPT => 4
            case MD5_PASSWORD => 5
            case SCM_CREDENTIAL => 6
            case GSS => 7
            case GSS_CONTINUE => 8
            case SSPI => 9
            case SASL => 10
            case SHA256 => 10
            case SASL_CONTINUE => 11
            case MD5_SHA256 => 11
            case SASL_FINAL => 12
            case SM3 => 13
        }
    }
}

public enum PasswordMethod {
    | CLEARTEXT
    | MD5
    | SHA256
    | SM3

    public static func of(v: Int32): PasswordMethod {
        match (v) {
            case 0 => CLEARTEXT
            case 1 => MD5
            case 2 => SHA256
            case 3 => SM3
            case _ => CLEARTEXT
        }
    }

    public func value(): Int32 {
        match (this) {
            case CLEARTEXT => 0
            case MD5 => 1
            case SHA256 => 2
            case SM3 => 3
        }
    }
}


public interface AuthenticationMessage <: BackendMessage {}
