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
package test.driver

from std import unittest.*
from std import unittest.testmacro.*
from std import database.sql.*
from net import tls.*
import utils.*
import driver.*

@Test
public class TestDatasource {
    @TestCase
    func testDatasource(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        let clientEncodingKey = "client_encoding"
        let clientEncoding = "GBK"
        ds.setOption(clientEncodingKey, "GBK")
        try (conn = ds.connect()) {
            let metadata = conn.getMetaData()
            @Assert(metadata.get(clientEncodingKey) == clientEncoding)
        } catch (ex: Exception) {
            println("testDatasource exception: ${ex}")
            ex.printStackTrace()
            @Assert(false)
        }
        try {
            let pgdboption = ds as PGDB
            match (pgdboption) {
                case Some(pgdb) =>
                    pgdb.ping()
                    pgdb.close()
                case _ => @Assert(false)
            }
        } catch (ex: Exception) {
            println("testDatasource exception: ${ex}")
            ex.printStackTrace()
            @Assert(false)
        }

        // 设置tls
        var tlsconfig = TlsClientConfig()
        tlsconfig.verifyMode = CertificateVerifyMode.TrustAll
        let pgdboption = ds as PGDB
        match (pgdboption) {
            case Some(pgdb) => pgdb.setTlsConfig(tlsconfig)
            case _ => @Assert(false)
        }
        try (conn = ds.connect()) {
        } catch (ex: Exception) {
            println("testDatasource tlsconfig exception: ${ex}")
            ex.printStackTrace()
            @Assert(false)
        }

        ds.close()
        @Assert(ds.isClosed() == true)
    }
}
