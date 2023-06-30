package netx

from std import collection.*
from std import io.*
from std import socket.*
from std import time.*
from net import tls.*

public interface Conn {
    prop r: InputStream
    prop w: OutputStream
    prop length: Int64
    func toString(): String
    func isClosed(): Bool
    func close(): Unit
    func read(buffer: Array<Byte>): Int64
    func read(buffer: Array<UInt8>, timeout: Duration): Int64
    func write(buffer: Array<Byte>): Unit
    func write(buffer: Array<UInt8>, timeout: Duration): Unit
    func flush(): Unit
    func connect(): Unit
    func connect(timeout: Duration): Unit
}

extend Socket <: Conn {
    public prop r: InputStream {
        get() {
            this
        }
    }
    public prop w: OutputStream {
        get() {
            this
        }
    }
}
extend TlsSocket <: Conn {
    public prop r: InputStream {
        get() {
            this
        }
    }
    public prop w: OutputStream {
        get() {
            this
        }
    }
}
