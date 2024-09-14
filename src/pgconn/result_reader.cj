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

public class ResultReader {
    var cn: PgConn
    public var columns = Array<FieldDescription>()
    public var values = Array<DataField>()
    public var commandTag = CommandTag("")
    var closed = false
    var commandConcluded = false
    var err = ""

    public init(cn: PgConn) {
        this.cn = cn
    }
    public func update(): Bool {
        return commandTag.command() != "SELECT" && commandTag.command() != "FETCH"
    }
    public func rows(): Int64 {
        return commandTag.rowsAffected()
    }
    func rowsToString() {
        for (i in 0..columns.size) {
            let col = columns[i]
            let df = values[i]
            match (col.datatypeOid) {
                case 16 =>
                    let val: ?Bool = match (df.val[0]) {
                        case b't' => true
                        case b'f' => false
                        case _ => None
                    }
                    logger.debug("${col.name} = ${val}")
                case 114 => ()
                case 1184 => logger.debug("${i} ${df.val}")
                case _ => ()
            }
        }
    }
    public func nextRow(): Result<Bool> {
        while (!this.commandConcluded) {
            let m = receiveMessage()
            match (m) {
                case Ok(msg) =>
                    logger.debug("pgconn[${cn.objId}] in next recv ${msg}")
                    match (msg) {
                        case bm: DataRow =>
                            this.values = bm.fields
                            return Ok(true)
                        case bm: ErrorResponse => return Err(SqlException(bm.getMessage()))
                        case _ => ()
                    }
                case Err(e) => return Err(e)
            }
        }
        return Ok(false)
    }
    public func close(): (CommandTag, String) {
        if (closed) {
            return (commandTag, "")
        }
        closed = true

        while (!commandConcluded) {
            let m = receiveMessage()
            logger.debug("pgconn[${cn.objId}] in close recv cc ${m}")
            match (m) {
                case Ok(msg) =>
                    match (msg) {
                        case bm: DataRow => this.values = bm.fields.clone()
                        case _ => ()
                    }
                case Err(e) => return (CommandTag(""), err)
            }
        }
        while (true) {
            let m = receiveMessage()
            match (m) {
                case Ok(msg) =>
                    logger.debug("pgconn[${cn.objId}] in close recv rest ${msg}")
                    match (msg) {
                        case bm: ErrorResponse => err = bm.getMessage()
                        case bm: ReadyForQuery =>
                            cn.unlock()
                            return (commandTag, err)
                        case _ => ()
                    }
                case Err(e) => return (CommandTag(""), err)
            }
        }
        return (commandTag, err)
    }
    func readUntilRowDescription() {
        while (!commandConcluded) {
            if (let Some(msg) <- cn.peekMessage()) {
                logger.debug("pgconn[${cn.objId}] in readURD peek ${msg}")
                match (msg) {
                    case bm: DataRow => return
                    case _ => ()
                }
            }
            if (let Ok(msg) <- receiveMessage()) {
                logger.debug("pgconn[${cn.objId}] in readURD recv ${msg}")
                if (msg is RowDescription) {
                    return
                }
            }
        }
    }
    func receiveMessage(): Result<BackendMessage> {
        let msg: BackendMessage
        let m = cn.receiveMessage()
        match (m) {
            case Ok(v) => msg = v
            case _ =>
                concludeCommand(CommandTag(""), "recv timeout")
                closed = true
                return m
        }

        match (msg) {
            case bm: RowDescription => this.columns = bm.fields
            case bm: CommandComplete => this.concludeCommand(CommandTag(bm.commandTag), "")
            case bm: EmptyQueryResponse => this.concludeCommand(CommandTag(""), "")
            case bm: ErrorResponse => this.concludeCommand(CommandTag(""), bm.getMessage())
            case _ => ()
        }

        return m
    }
    public func isClosed(): Bool {
        return closed
    }
    public func concludeCommand(commandTag: CommandTag, errMsg: String) {
        if (errMsg != "" && err == "") {
            err = errMsg
        }
        if (this.commandConcluded) {
            return
        }
        this.commandTag = commandTag
        this.commandConcluded = true
        // this.values = []
    }
}
