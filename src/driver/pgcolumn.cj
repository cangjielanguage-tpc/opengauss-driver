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
        case 16 | 1000 => "SqlBool"
        case 18 | 1002 => "SqlChar"
        case 20 | 1016 => "SqlBigInt"
        case 21 | 1005 => "SqlSmallInt"
        case 23 | 1007 => "SqlIntger"
        case 1043 | 1009 | 1015 | 25 | 114 | 142 | 143 | 199 => "SqlVarchar"
        case 700 | 1021 => "SqlReal"
        case 701 | 1022 => "SqlDouble"
        case 17 | 1001 => "SqlBinary"
        case 1082 | 1182 => "SqlDate"
        case 1083 | 1183 => "SqlTime"
        case 1266 | 1270 => "SqlTimeTz"
        case 1114 | 1115 | 1184 | 1185 => "SqlTimestamp"
        case _ => throw SqlException("not supported oid ${datatypeOid}")
    }
}
