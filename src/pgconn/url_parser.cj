package pgconn

import url.*
import utils.*

public struct URLParser {
    let connstr: String
    public init(connstr: String) {
        this.connstr = connstr
    }
    public func parse(): Option<Config> {
        if (let Some(url) = url.Parser.parseURI(connstr)) {
            var cfg = Config()
            let hosts = parseHost(url.authority.hostinfo)
            if (hosts.size > 0) {
                if (hosts[0][0].size > 0) {
                    cfg.host = hosts[0][0]
                }
                if (hosts[0][1] > 0) {
                    cfg.port = hosts[0][1]
                }
            }

            var dbname = url.path.trimLeft("/")
            if (dbname.size > 0) {
                cfg.database = dbname
            }
            if (url.authority.userinfo.username.size > 0) {
                cfg.user = url.authority.userinfo.username
            }

            cfg.password = url.authority.userinfo.password
            for ((k, v) in url.params) {
                if (k == "dbname") {
                    cfg.params.put("database", v)
                } else {
                    cfg.params.put(k, v)
                }
            }
            cfg.tlsconfig = ssl(cfg.params, cfg.host)

            return cfg
        } else {
            return None
        }
    }
    func ssl(params: HashMap<String, String>, host: String): Option<TlsClientConfig> {
        let sslmode = params.get("sslmode") ?? "prefer"
        let sslrootcert = params.get("sslrootcert") ?? ""
        let sslcert = params.get("sslcert") ?? ""
        let sslkey = params.get("sslkey") ?? ""
        let sslpassword = params.get("sslpassword") ?? ""
        let sslsni = params.get("sslsni") ?? "1"
        var tlsconfig = TlsClientConfig("")
        match (sslmode) {
            case "disable" =>
                tlsconfig.verifyMode = TlsClientVerifyMode.VerifyNone
                return None
            case "allow" | "prefer" => tlsconfig.verifyMode = TlsClientVerifyMode.VerifyNone
            case "require" => tlsconfig.verifyMode = TlsClientVerifyMode.VerifyNone
            case "verify-ca" => tlsconfig.verifyMode = TlsClientVerifyMode.VerifyServer
            case "verify-full" =>
                tlsconfig.domain = host
                tlsconfig.verifyMode = TlsClientVerifyMode.VerifyServer
            case _ => return None
        }

        if (sslsni == "" || sslsni.startsWith("1")) {
            tlsconfig.domain = host
        }
        return tlsconfig
    }
    func parseHost(hostinfo: String) {
        var hosts = ArrayList<(String, UInt16)>()
        for (hp in hostinfo.split(',')) {
            let (h, _, p) = hp.partition(':')
            let port = if (p.size > 0) {
                try {
                    UInt16.parse(p)
                } catch (e: Exception) {
                    0u16
                }
            } else {
                0u16
            }
            hosts.append((h, port))
        }
        return hosts
    }
}
