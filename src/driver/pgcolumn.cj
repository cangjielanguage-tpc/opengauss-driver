package driver

class PGColumn <: ColumnInfo {
    var _name = ""
    public prop name: String {
        get() {
            _name
        }
    }
    var _typename = ""
    public prop typeName: String {
        get() {
            _typename
        }
    }
    var _length = 0
    public prop length: Int64 {
        get() {
            _length
        }
    }
    var _scale = 0
    public prop scale: Int64 {
        get() {
            _scale
        }
    }
    var _nullable = true
    public prop nullable: Bool {
        get() {
            _nullable
        }
    }
    var _displaySize = 0
    public prop displaySize: Int64 {
        get() {
            _displaySize
        }
    }
}

func oid2typename(datatypeOid: Int32): String {
    match (datatypeOid) {
        case 16 => "SqlBool"
        case 17 => "SqlVarBinary"
        case 18 => "SqlChar"
        case 21 => "SqlSmallInt"
        case 23 => "SqlInteger"
        case 20 => "SqlBigInt"
        case 25 => "SqlVarchar"
        case 114 => "SqlVarchar"
        case 142 => "SqlVarchar"
        case 700 => "SqlReal"
        case 701 => "SqlDouble"
        case 1043 => "SqlVarchar"
        case 1082 => "SqlDate"
        case 1083 => "SqlTime"
        case 1114 => "SqlTimestamp"
        case 1184 => "SqlTimestamp"
        case 1266 => "SqlTimeTz"
        case 1000 => "Array<SqlBool>"
        case 1001 => "Array<SqlVarBinary>"
        case 1002 => "Array<SqlChar>"
        case 1005 => "Array<SqlBigInt>"
        case 1007 => "Array<SqlSmallInt>"
        case 1016 => "Array<SqlInteger>"
        case 1009 => "Array<SqlVarchar>"
        case 199 => "Array<SqlVarchar>"
        case 143 => "Array<SqlVarchar>"
        case 1021 => "Array<SqlReal>"
        case 1022 => "Array<SqlDouble>"
        case 1015 => "Array<SqlVarchar>"
        case 1182 => "Array<SqlDate>"
        case 1183 => "Array<SqlTime>"
        case 1115 => "Array<SqlTimestamp>"
        case 1185 => "Array<SqlTimestamp>"
        case 1270 => "Array<SqlTimeTz>"
        case _ => throw SqlException("not supported oid ${datatypeOid}")
    }
}
