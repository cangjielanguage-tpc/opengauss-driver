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
package utils

from std import io.*
from std import fs.*
from std import os.*

public func getEnvString(key: String): String {
    match (os.getEnv(key)) {
        case Some(v) => return v
        case _ => return ""
    }
}

const DEFAULT_DRIVER_ENV_PROPS_FILENAME = "env.props"

public func loadDefaultEnv(): Unit {
    try (file = File(getDefaultEnvPropsFilePath(), OpenOption.Open(true, false))) {
        try (sr = StringReader(file)) {
            var line = sr.readln()
            while (true) {
                match (line) {
                    case Some(v) => if (!v.startsWith("#")) {
                        // 仅支持行注释，即#开头的为注释行
                        var kv = v.split("=", 2)
                        var key = ""
                        var value = ""
                        if (kv.size > 1) {
                            key = kv[0].trimAscii()
                            value = kv[1].trimAscii()
                            os.setEnv(key, value)
                        } else if (kv.size > 0) {
                            key = kv[0].trimAscii()
                            os.setEnv(key, value)
                        }
                    }
                    case None => break
                }
                line = sr.readln()
            }
        } catch (ex: Exception) {
            throw ex
        }
    } catch (ex: Exception) {
        throw ex
    }
}

public func getDefaultEnvPropsFilePath(): Path {
    var dir = os.currentDir()
    match (tryGetEnvPropsFilePath(dir)) {
        case Some(v) => return v
        case _ => throw Exception(
            "cannot find the default env props file ${DEFAULT_DRIVER_ENV_PROPS_FILENAME} in dir ${dir.info.path} and the parent directories of the dir"
        )
    }
}

public func tryGetEnvPropsFilePath(dir: Directory): ?Path {
    try {
        var envFile = FileInfo(dir.info.path.join(DEFAULT_DRIVER_ENV_PROPS_FILENAME))
        if (envFile.isFile()) {
            return envFile.path
        } else {
            match (dir.info.parentDirectory) {
                case Some(v) => return tryGetEnvPropsFilePath(Directory(v.path))
                case _ => ()
            }
        }
    } catch (ex: Exception) {
        match (dir.info.parentDirectory) {
            case Some(v) =>
                var dirpath = v.path.toString()
                if ((dirpath.size == 2) && (dirpath[1] == b':')) {
                    // 目前在windows上遍历到根目录时，比如E:，Directory不再认为E:是根目录，因此需要特殊处理
                    return Option<Path>.None
                } else {
                    return tryGetEnvPropsFilePath(Directory(v.path))
                }
            case _ => ()
        }
    }
    return Option<Path>.None
}
