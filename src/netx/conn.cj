package netx

from std import collection.*
from std import io.*
from std import socket.*
from std import time.*
from net import tls.*

public interface IConn {
    prop let r: InputStream
    prop let w: OutputStream
    prop let length: Int64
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

extend Socket <: IConn {
    public prop let r: InputStream {
        get() {
            this
        }
    }
    public prop let w: OutputStream {
        get() {
            this
        }
    }
}
extend TlsSocket <: IConn {
    public prop let r: InputStream {
        get() {
            this
        }
    }
    public prop let w: OutputStream {
        get() {
            this
        }
    }
}
