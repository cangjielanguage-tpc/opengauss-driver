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
    var _nullable = false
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
