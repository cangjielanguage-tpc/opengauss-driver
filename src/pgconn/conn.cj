/**
 * Copyright (c) [2022] Huawei Technologies Co., Ltd.
 * [opengauss-driver] is licensed under Mulan PSL v2.
 * You can use this software according to the terms and conditions of the Mulan PSL v2. 
 * You may obtain a copy of Mulan PSL v2 at:
 *            http://license.coscl.org.cn/MulanPSL2 
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, 
 * WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, 
 * INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.  
 * See the Mulan PSL v2 for more details. 
 */
 
package opengauss.pgconn

internal import std.format.*
internal import std.log.*
internal import std.math.*
internal import std.socket.*
internal import std.database.sql.*
internal import std.sync.AtomicInt64
import net.tls.{TlsClientConfig, TlsSocket}
internal import opengauss.proto3.*
internal import opengauss.error.*
import opengauss.proto3
import opengauss.slog

let logger = slog.Default()

enum ConnStatus <: Equatable<ConnStatus> {
    | Uninitialized
    | Connecting
    | Closed
    | Idle
    | Busy

    public func value(): UInt8 {
        match (this) {
            case Uninitialized => 0
            case Connecting => 1
            case Closed => 2
            case Idle => 3
            case Busy => 4
        }
    }

    public operator func ==(rhs: ConnStatus): Bool {
        return this.value() == rhs.value()
    }
    public operator func !=(rhs: ConnStatus): Bool {
        return this.value() != rhs.value()
    }
}

func startTls(socket: TcpSocket, tlscfg: TlsClientConfig): TlsSocket {
    let sslReq = SSLRequest()
    socket.write(sslReq.encode())
    socket.flush()
    logger.debug("send sslReq ${sslReq}")
    let buf = Array<UInt8>(1, item: 0)
    let len = socket.read(buf)
    if (len != 1) {
        throw SqlException("server not response SSLRequest")
    }
    if (buf[0] != b'S') {
        throw SqlException("server refused TLS connection")
    }

    let conn = TlsSocket.client(socket, session: None, clientConfig: tlscfg)
    return conn
}

public func connect(config: Config): PgConn {
    let socket = TcpSocket(config.host, config.port)
    socket.connect(timeout: config.connTimeout)
    let conn: StreamingSocket
    if (let Some(tlscfg) <- config.tlsconfig) {
        let tls = startTls(socket, tlscfg)
        tls.handshake(timeout: config.connTimeout)
        conn = tls
    } else {
        conn = socket
    }
    let pgConn = PgConn(conn, config)
    pgConn.startup()
    return pgConn
}

let objIdSeed = AtomicInt64(1)

public class PgConn {
    let config: Config
    let fb: Frontend
    var cn: StreamingSocket
    var pid: Int32 = 0
    var secretKey: Int32 = 0
    var params = HashMap<String, String>()
    var txStatus: Byte = b'I'
    var namei: Int64 = 0
    var peekedMsg: ?proto3.BackendMessage = None
    var status = ConnStatus.Connecting
    let objId = objIdSeed.fetchAdd(1)

    public init(cn: StreamingSocket, config: Config) {
        this.cn = cn
        this.config = config
        fb = Frontend(cn, cn)
    }
    public func toString(): String {
        cn.toString()
    }
    public func isClosed(): Bool {
        return cn.isClosed()
    }
    public func close(): Unit {
        if (status == ConnStatus.Closed) {
            return
        }
        status = ConnStatus.Closed
        let term = Terminate()
        this.send(term)
        flush()
        cn.close()
    }
    func asyncClose(): Unit {
        if (status == ConnStatus.Closed) {
            return
        }
        status = ConnStatus.Closed
        spawn {
            =>
            let term = Terminate()
            send(term)
            flush()
            cn.close()
        }
    }
    public func closeStmt(name: String) {
        let close = proto3.Close(name, b'S')
        this.send(close)
        let sync = Sync()
        this.send(sync)
        this.flush()
        readUntilReadyForQuery()
    }
    func readUntilReadyForQuery() {
        while (true) {
            if (let Ok(msg) <- receiveMessage()) {
                logger.debug("pgconn[${objId}] in readURFQ recv ${msg}")
                if (msg is ReadyForQuery) {
                    return
                }
            }
        }
    }
    func pgAuth(msg: AuthenticationMessage): Unit {
        match (msg) {
            case bm: AuthenticationOk => bm
            case bm: AuthenticationKerberosV5 => bm
            case bm: AuthenticationCleartextPassword =>
                let pm = PasswordMessage(config.password)
                this.send(pm)
                this.flush()
            case bm: AuthenticationMD5Password =>
                let digestedPassword = authMd5(config.user, config.password, bm.data)
                let pm = PasswordMessage(digestedPassword)
                this.send(pm)
                this.flush()
            case bm: AuthenticationSCMCredential => bm
            case bm: AuthenticationGSS => bm
            case bm: AuthenticationGSSContinue => bm
            case bm: AuthenticationSSPI => bm
            case bm: AuthenticationSASL => this.scramAuth(bm.mechanisms, config.password)
            case bm: AuthenticationSASLContinue => bm
            case bm: AuthenticationSASLFinal => bm
            case _ => ()
        }
    }
    func ogAuth(msg: AuthenticationMessage): Unit {
        match (msg) {
            case bm: AuthenticationOk => bm
            case bm: AuthenticationKerberosV5 => bm
            case bm: AuthenticationCleartextPassword =>
                let pm = PasswordMessage(config.password)
                this.send(pm)
                this.flush()
            case bm: AuthenticationMD5Password =>
                let digestedPassword = authMd5(config.user, config.password, bm.data)
                let pm = PasswordMessage(digestedPassword)
                this.send(pm)
                this.flush()
            case bm: AuthenticationSCMCredential => bm
            case bm: AuthenticationGSS => bm
            case bm: AuthenticationGSSContinue => bm
            case bm: AuthenticationSSPI => bm
            case bm: AuthenticationRFC5802 => if (bm.pwdMethod == 0 || bm.pwdMethod == 2) {
                let digestedPassword = RFC5802Algorithm(
                    config.password,
                    String.fromUtf8(bm.rnd64),
                    String.fromUtf8(bm.token),
                    "",
                    Int64(bm.iterstep),
                    "sha256"
                )
                let pm = PasswordMessage(digestedPassword)
                this.send(pm)
                this.flush()
            }
            case bm: AuthenticationSASLContinue => bm
            case bm: AuthenticationSASLFinal => bm
            case _ => ()
        }
    }
    func startup(): Unit {
        var protocolVersion: Int32 = 196608
        if (config.scheme == DBType.OpenGauss) {
            protocolVersion = 196659
        }
        var sm = StartupMessage(protocolVersion, config.params)
        if (config.user != "") {
            sm.addParam("user", config.user)
        }
        if (config.database != "") {
            sm.addParam("database", config.database)
        }
        this.send(sm)
        this.flush()
        while (true) {
            let m = receiveMessage()
            logger.debug("pgconn[${objId}] in startup recv ${m}")
            match (m) {
                case Ok(msg) => match (msg) {
                    case bm: AuthenticationMessage => if (config.scheme == DBType.Postgres) {
                        pgAuth(bm)
                    } else {
                        ogAuth(bm)
                    }
                    case bm: NegotiateProtocolVersion => bm
                    case bm: BackendKeyData =>
                        this.pid = bm.processID
                        this.secretKey = bm.secretkey
                    case bm: ParameterStatus => ()
                    case bm: ReadyForQuery =>
                        status = ConnStatus.Idle
                        break
                    case bm: NoticeResponse => ()
                    case _ =>
                        cn.close()
                        throw SqlException("not support message(${msg}) in startup stage")
                }
                case Err(e) =>
                    cn.close()
                    throw e
            }
        }
    }
    func genStmtName(): String {
        this.namei++
        return "og_${namei.format("")}"
    }
    func canonicalPlaceholder(sql: String): String {
        let sqlBytes = sql.toArray()
        let sb = ArrayList<Byte>()
        var count = 1
        for (b in sqlBytes) {
            if (b == b'?') {
                sb.appendAll("$${count}".toArray())
                count++
            } else {
                sb.append(b)
            }
        }
        return String.fromUtf8(unsafe { sb.getRawArray()[0..sb.size] })
    }
    public func prepare(sql: String, paramOIDs: Array<Int32>): Result<StmtDescription> {
        lock()
        let query = canonicalPlaceholder(sql)
        let name = genStmtName()
        let parse = Parse(name, query, paramOIDs)
        this.send(parse)
        let desc = Describe(b'S', name)
        this.send(desc)
        let sync = Sync()
        this.send(sync)
        this.flush()

        var stDesc = StmtDescription(name, query)
        var parseErr = false
        var ex = SqlException()

        while (true) {
            let m = receiveMessage()
            logger.debug("pgconn[${objId}] in prepare recv ${m}")
            match (m) {
                case Ok(msg) => match (msg) {
                    case bm: ParameterDescription => stDesc.paramOIDs = bm.paramOids.clone()
                    case bm: RowDescription => stDesc.fields = bm.fields.clone()
                    case bm: ErrorResponse =>
                        // 这里知道出错了，但是还需要继续接收消息，一直到消息接收完，再去通知上层调用者
                        // 所以希望时这里记录错误，然后把错误信息返回给调用者，而不是在这里抛异常
                        ex = SqlException(bm.getMessage())
                        parseErr = true
                    case bm: ReadyForQuery => break
                    case _ => ()
                }
                case Err(e) =>
                    unlock()
                    return Err(e)
            }
        }
        if (parseErr) {
            unlock()
            return Err(ex)
        }
        unlock()
        return Ok(stDesc)
    }
    func execParams(query: String, paramValues: Array<BindParameter>, paramOIDs: Array<Int32>): ResultReader {
        let rr = execExtendedPrefix(paramValues)
        if (rr.closed) {
            return rr
        }
        let fmt: Int16 = if (config.binary_parameters) {
            1
        } else {
            0
        }
        let paramFmts = Array<Int16>(paramValues.size, item: fmt)
        let resultFormats = Array<Int16>(paramValues.size, item: fmt)
        let parse = Parse("", query, paramOIDs)
        this.send(parse)
        let bind = Bind("", "", paramFmts, paramValues, resultFormats)
        this.send(bind)
        execExtendedSuffix(rr)
        return rr
    }
    public func execPrepared(sd: StmtDescription, paramValues: Array<BindParameter>): ResultReader {
        let rr = execExtendedPrefix(paramValues)
        if (rr.closed) {
            return rr
        }
        let fmt: Int16 = if (config.binary_parameters) {
            1
        } else {
            0
        }
        let paramFmts = Array<Int16>(paramValues.size, item: fmt)
        for (i in 0..sd.paramOIDs.size) {
            if (sd.paramOIDs[i] == PGType.PG_numeric) {
                paramFmts[i] = 0
            }
        }
        let resultFormats = Array<Int16>(sd.fields.size, item: fmt)
        for (i in 0..sd.fields.size) {
            if (sd.fields[i].datatypeOid == PGType.PG_numeric) {
                resultFormats[i] = 0
            }
        }
        let bind = Bind("", sd.name, paramFmts, paramValues, resultFormats)
        this.send(bind)
        execExtendedSuffix(rr)
        return rr
    }
    func execExtendedPrefix(paramValues: Array<BindParameter>) {
        let rr = ResultReader(this)
        if (let Some(err) <- lock()) {
            rr.closed = true
            return rr
        }
        if (paramValues.size > Int64(UInt16.Max)) {
            rr.concludeCommand(CommandTag(""), "extended protocol limited to ${UInt16.Max} parameters")
            rr.closed = true
            unlock()
            return rr
        }
        return rr
    }
    func execExtendedSuffix(rr: ResultReader) {
        let desc = Describe(b'P', "")
        this.send(desc)
        let exec = Execute()
        this.send(exec)
        let sync = Sync()
        this.send(sync)
        this.flush()
        rr.readUntilRowDescription()
    }
    public func simpleExec(sql: String): ResultReader {
        let rr = execExtendedPrefix()
        if (rr.closed) {
            return rr
        }
        let query = proto3.Query(sql)
        this.send(query)
        rr.readUntilRowDescription()
        return rr
    }
    public func exec(sql: String) {
        let rr = simpleExec(sql)
        let (cmdtag, err) = rr.close()
        if (err != "") {
            throw SqlException(err)
        }
    }
    public func send(msg: FrontendMessage) {
        logger.debug("pgconn[${objId}] send ${msg}")
        fb.sendMessage(msg)
    }
    func receiveMessage(): Result<BackendMessage> {
        let msg: BackendMessage
        let m = peekMessage()
        match (m) {
            case None => return Err(SqlException("receive message timeout"))
            case Some(v) => msg = v
        }
        peekedMsg = None
        match (msg) {
            case bm: ReadyForQuery => txStatus = bm.status
            case bm: ParameterStatus => params.put(bm.paramName, bm.paramValue)
            case bm: ErrorResponse => if (bm.severity == "FATAL" || bm.severity == "ERROR" || bm.severity == "PANIC") {
                status = ConnStatus.Closed
                cn.close()
                return Err(SqlException(bm.getMessage()))
            }
            case bm: NoticeResponse => ()
            case bm: NotificationResponse => ()
            case _ => ()
        }

        return Ok(msg)
    }
    func peekMessage(): ?BackendMessage {
        match (peekedMsg) {
            case Some(msg) => return msg
            case None => ()
        }
        peekedMsg = fb.receive(config.scheme)
        return peekedMsg
    }
    public func flush() {
        // let flush = Flush()
        // this.send(flush)
        cn.flush()
    }
    func lock(): ?SqlException {
        match (status) {
            case ConnStatus.Busy => return SqlException("conn busy")
            case ConnStatus.Closed => return SqlException("conn closed")
            case ConnStatus.Uninitialized => return SqlException("conn uninitialized")
            case _ =>
                status = ConnStatus.Busy
                return None
        }
    }
    func unlock() {
        match (status) {
            case ConnStatus.Busy => status = ConnStatus.Idle
            case ConnStatus.Closed => ()
            case _ => throw SqlException("BUG: cannot unlock unlocked connection")
        }
    }
    func scramAuth(mechanisms: Array<String>, password: String) {
        let sc = scramClient(mechanisms, password)
        let saslInitResp = SASLInitialResponse("SCRAM-SHA-256", sc.clientFirstMessage())
        send(saslInitResp)
        flush()
        let saslContinue = rxSASLContinue()
        sc.recvContinueMsg(saslContinue.data)
        let saslResponse = SASLResponse(sc.clientFinalMessage().toArray())
        send(saslResponse)
        flush()
        let saslFinal = rxSASLFinal()
        return sc.recvFinalMsg(saslFinal.data)
    }
    func rxSASLContinue(): AuthenticationSASLContinue {
        let m = receiveMessage()
        logger.debug("pgconn[${objId}] in rxSASLContinue recv ${m}")
        match (m) {
            case Ok(msg) =>
                match (msg) {
                    case bm: AuthenticationSASLContinue => return bm
                    case bm: ErrorResponse => throw SqlException(bm.getMessage())
                    case _ => ()
                }
            case Err(e) => throw e
        }
        throw SqlException("expected AuthenticationSASLContinue message but received unexpected message ${m}")
    }
    func rxSASLFinal(): AuthenticationSASLFinal {
        let m = receiveMessage()
        logger.debug("pgconn[${objId}] in rxSASLFinal recv ${m}")
        match (m) {
            case Ok(msg) =>
                match (msg) {
                    case bm: AuthenticationSASLFinal => return bm
                    case bm: ErrorResponse => throw SqlException(bm.getMessage())
                    case _ => ()
                }
            case Err(e) => throw e
        }
        throw SqlException("expected AuthenticationSASLFinal message but received unexpected message ${m}")
    }
}
