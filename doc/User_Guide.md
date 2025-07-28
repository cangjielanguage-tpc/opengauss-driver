# Opengauss仓颉语言客户端用户手册



## 第1章 Opengauss仓颉语言客户端介绍

### 1.1 介绍

opengauss-driver是纯仓颉语言实现的[openGauss](https://opengauss.org/)和[PostgreSQL](https://www.postgresql.org/)数据库驱动。

### 1.2 特性

1. 通过在连接串中添加逗号隔开的多个数据库实例地址，可以让驱动连接主备集群实例

2. 驱动可以识别主实例，自动把DDL、DML、DCL发给主实例

3. transaction事务会连接主实例来完成

4. 驱动有容错功能，碰到连接不上的实例时，会自动连接下一个正常的实例

5. 支持openGauss和PostgreSQL

   

### 1.3 仓颉基础环境准备

#### 1.3.1 仓颉语言安装

仓颉语言安装包下载地址：https://cangjie-lang.cn/download

##### 1.3.1.1 windows

- 下载windows的压缩包解压后，启动命令行时，先执行解压目录下的envsetup.bat设置环境变量，或者手动设置以下环境变量

  | 变量名       | 操作 | 变量值                                                       |
  | ------------ | ---- | ------------------------------------------------------------ |
  | CANGJIE_HOME | 新建 | 仓颉语言压缩包解压目录的cangjie目录。例如：E:\cangjie        |
  | Path         | 编辑 | 添加仓颉的路径%CANGJIE_HOME%runtime\lib\windows_x86_64_llvm;%CANGJIE_HOME%bin;%CANGJIE_HOME%tools\bin;%CANGJIE_HOME%tools\lib |

##### 1.3.1.2 linux

- 下载linux的压缩包解压后，在解压目录，执行source envsetup.sh设置环境变量，或者手动设置以下环境变量

| 变量名          | 操作                     | 变量值                                                       |
| --------------- | ------------------------ | ------------------------------------------------------------ |
| CANGJIE_HOME    | 新建                     | 仓颉语言压缩包解压目录的cangjie目录。例如：/opt/cangjie      |
| hw_arch         | 新建                     | 根据操作系统配置，比如x86_64，可以参考解压目录的runtime/lib下文件来建立 |
| PATH            | 编辑                     | 添加仓颉的路径\$\{CANGJIE_HOME\}/bin:\${CANGJIE_HOME}/tools/bin |
| LD_LIBRARY_PATH | 不存在则新建，存在则编辑 | 添加仓颉的库路径\${CANGJIE_HOME}/runtime/lib/linux_\${hw_arch}_llvm:\${CANGJIE_HOME}/tools/lib |



#### 1.3.2 仓颉编程语言 stdx 模块安装

仓颉编程语言 stdx 模块下载地址：https://gitcode.com/Cangjie/cangjie-stdx

##### 1.3.2.1 windows

下载windows的压缩包解压后，手动设置以下环境变量

| 变量名       | 操作 | 变量值                                                       |
| ------------ | ---- | ------------------------------------------------------------ |
| CANGJIE_STDX | 新建 | stdx 模块位置。例如：C:\cangjiestdx\cangjie-stdx-windows-x64-1.0.0.1\windows_x86_64_llvm\static\stdx |

##### 1.3.2.2 linux

下载linux的压缩包解压后，手动设置以下环境变量

| 变量名       | 操作 | 变量值                                                       |
| ------------ | ---- | ------------------------------------------------------------ |
| CANGJIE_STDX | 新建 | stdx 模块位置。例如：/opt/install/stdx/linux_x86_64_llvm/static/stdx |



### 1.4 获取opengauss仓颉语言客户端

Opengauss仓颉语言客户端项目托管在gitcode上，项目地址为：
https://gitcode.com/Cangjie-TPC/opengauss-driver 

使用git下载Opengauss仓颉语言客户端：
` git clone https://gitcode.com/Cangjie-TPC/opengauss-driver.git `



### 1.5 通过源码方式引入opengauss客户端依赖

仓颉1.0.0 LTS版本：在项目的cjpm.toml中添加dependencies引入opengauss依赖：

```yaml
[dependencies]
  opengauss = {git = "https://gitcode.com/Cangjie-TPC/opengauss-driver.git", branch = "master"}
```

更新依赖，运行cjpm update会自动下载依赖opengauss项目到~/.cjpm目录下
` cjpm update`



### 1.6 编译Opengauss仓颉语言客户端

清理工程，在工程根目录下运行：
` cjpm clean`

编译工程，在工程根目录下运行：
` cjpm build`



### 1.7  运行源码包中的示例程序

在samples下有示例程序，比如sqltype_example，可以通过如下方式编译运行。

```
###### 运行前需要把驱动包解压根目录的env.props中的connectionString连接串中的数据库地址和用户名密码配置正确。
###### 运行前需要把驱动包解压目录data的simpletest.sql导入到数据库中。
cd sqltype_example
###### 编译
cjpm build
###### 运行
cjpm run
```



## 第2章 开发流程

### 2.1 整体流程

采用仓颉语言开发应用程序的流程如下：

![开发流程_仓颉](User_Guide.assets/开发流程_仓颉.png)

### 2.2 具体流程

1. 开发应用程序需要导入仓颉标准库的std.database.sql包和opengauss.driver包

   ```cangjie
   import std.database.sql.*
   import opengauss.driver.*
   ```

2. 加载驱动

   1. 通过DriverManager的getDriver函数加载驱动，例如：

      ```cangjie
      DriverManager.getDriver("opengauss")
      ```

3. 连接数据库

   1. 通过驱动对象，根据连接串，获取数据源对象

      ```
      ds = drv.open(url)
      ```

   2. 通过数据源对象，连接数据库，获取连接对象

      ```
      conn = ds.connect()
      ```

4. 执行SQL语句

   1. 通过连接对象和SQL语句，获取Statement对象

      ```
      statement = conn.prepareStatement(sql)
      ```

   2. 增删改查

      1. 设置参数值

         ```
         statement.set<参数类型>(参数位置，参数值)   # 参数位置从1开始
         ```

      2. 增删改、表定义等语句的执行

         ```
         updateresult = statement.update()
         ```

      3. 查询

         ```
         queryResult = statement.query()
         ```

5. 处理结果集

   1. 判断是否有下一行数据

      ```
      queryResult.next()
      ```

   2. 获取数据

      ```
      queryResult.get<返回值类型>(返回值位置)  # 返回值位置从1开始
      ```

6. 关闭连接

   ```
   conn.close()
   ```

   

## 第3章 加载驱动

1. 在创建数据库连接之前，需要先加载数据库驱动程序。

2. 可以通过DriverManager.getDriver函数来加载数据库驱动程序。

   1. 函数原型

      ```
      public static func getDriver(driverName: String): Option<Driver>
      ```

   2. 示例

      ```
      let drvopt = DriverManager.getDriver("opengauss")
      var drv: Driver
      // 因为有可能会加载不到驱动，所以需要通过match判断加载驱动是否成功
      match (drvopt) {
          case Some(v) => drv = v
          case None =>
              println("cannot get the opengauss driver")
              return 1
      }
      ```

      

## 第4章 连接数据库

### 4.1 普通连接方式

在创建数据库连接之后，才能使用它来执行SQL语句操作数据。

#### 4.1.1 获取数据源

创建数据库连接前，要先通过驱动Driver对象获取数据源，然后才能通过数据源创建数据库连接。

1. Driver接口获取数据源的函数原型

   ```
   func open(connectionString: String, opts: Array<(String, String)>): Datasource
   
   示例：
   let url = "opengauss://username:password@127.0.0.1:5432/database?sslmode=disable"
   let ds = drv.open(url)
   ```

2. url整体格式

   ```
   scheme:[//user:password@host:port,host2:port2]/database?params
   ```

3. 驱动库提供了把连接串配置到配置文件中的工具类

   1. env.props配置文件

      ```
      # 连接串
      connectionString=opengauss://username:password@127.0.0.1:5432/database?sslmode=disable
      ```

      1. env.props中的内容是 key=value 的格式，支持#行注释。
      2. env.props放在运行程序当前目录或父目录下，比如驱动包根目录自带env.props文件，把文件的内容根据需要修改后，运行samples下的示例或cjpm test执行测试用例，都可以使用这个env.props文件中定义的内容。

   2. 加载env.props配置文件的代码

      ```
      // 导入工具包
      import opengauss.utils.*
      
      main(): Int64 {
        // 调用loadDefaultEnv加载env.props，并设置到环境变量中
        loadDefaultEnv()
        // 通过环境变量获取env.props中的连接串
        let url = getEnvString("connectionString")
      
        ...// 其他代码
      
        // 获取数据源
      
      ```

      

#### 4.1.2 通过数据源建立连接

1.  数据源获取连接的原型如下

   ```
   func connect(): Connection
   ```

2. 完整示例如下

   ```
   package sqltype_example
     
   import std.database.sql.*
   import opengauss.driver.*
   import opengauss.utils.*
   
   main(): Int64 {
     loadDefaultEnv()
     let url = getEnvString("connectionString")
     let drvopt = DriverManager.getDriver("opengauss")
     var drv: Driver
     match (drvopt) {
         case Some(v) => drv = v
         case None =>
             println("cannot get the opengauss driver")
             return 1
     }
     let ds = drv.open(url)
     // 建立连接，try()目的是为了连接使用完后自动关闭
     try (conn = ds.connect()) {
         var sql = "insert into typetest1(char1) values(?)"
         var statement = conn.prepareStatement(sql)
         var char1 = "09:18:23"
         statement.set<String>(1, char1)
         var updateresult = statement.update()
         statement.close()
     } catch (ex: Exception) {
         ex.printStackTrace()
     }
   
     return 0
   }
   ```



### 4.2 连接数据库（以SSL方式）

​	用户连接openGauss服务器时，可以通过开启SSL加密客户端和服务器之间的通讯，为敏感数据在Internet上的传输提供了一种安全保障手段。本小节主要介绍应用程序通过仓颉语言如何采用SSL的方式连接openGauss。在使用本小节所描述的方法前，默认用户已经获取了服务端和客户端所需要的证书和私钥文件，关于证书等文件的获取请参考Openssl相关文档和命令。

#### 4.2.1 服务端配置

当开启SSL模式后，必须提供根证书、服务器证书和私钥。

配置步骤（假设用户的证书文件放在数据目录/gaussdb/data/datanode下，且采用默认文件名）：

1. 以操作系统用户omm登录数据库主节点。

2. 生成并配置证书。

   1. 生成SSL证书，具体请参见证书生成。将生成出的文件server.crt、server.key、cacert.pem拷贝到服务端数据目录下。

   2. 使用如下命令可以查询数据库节点的数据目录，instance列为数据目录。

      ```
      gs_om -t status --detail
      ```

   3. 在Unix系统上，server.crt、server.key的权限设置必须禁止任何外部或组的访问，请执行如下命令实现这一点。

      ```
      chmod 0600 server.key
      ```

3. 开启SSL认证模式。

   ```
   gs_guc set -D /gaussdb/data/datanode -c "ssl=on"
   ```

4. （可选）配置客户端接入认证参数，IP为所要连接的主机IP。

   ```
   gs_guc reload -D /gaussdb/data/datanode -h "hostssl all             all             127.0.0.1/32           cert"
   gs_guc reload -D /gaussdb/data/datanode -h "hostssl all             all             IP/32           cert"
   ```

   > [!NOTE]
   >
   > 不修改这个配置，也可以达到加密通信的目的。
   > 如果服务端pg_hba.conf文件中METHOD配置为cert，则只有客户端使用证书（client.crt）中所设置的用户名（common name）才能够成功连接数据库。如果设置为md5、sm3或sha256则对连接数据库的用户没有限制。
   > MD5加密算法安全性低，存在安全风险，建议使用更安全的加密算法。

5. 配置SSL认证相关的数字证书参数。

   1. 各命令后所附为设置成功的回显。

      ```
      gs_guc set -D /gaussdb/data/datanode -c "ssl_cert_file='server.crt'"
      gs_guc set: ssl_cert_file='server.crt'
      ```

      ```
      gs_guc set -D /gaussdb/data/datanode -c "ssl_key_file='server.key'"
      gs_guc set: ssl_key_file='server.key'
      ```

6. 重启数据库。

   ```
   gs_om -t stop && gs_om -t start
   ```

   

#### 4.2.2 客户端配置

1. 在连接串中配置sslmode=require启用以SSL方式连接数据库

   ```
   opengauss://username:password@127.0.0.1:5432/bes?sslmode=require
   ```

> [!NOTE]
>
> ​	配置sslmode=prefer可以在以SSL方式连接数据库失败时，再通过非SSL方式连接数据库。



## 第5章 执行SQL语句

### 5.1  SQL执行相关的接口原型

```
func prepareStatement(sql: String): Statement    # 功能：通过传入的 sql 语句，返回一个预执行的 Statement 对象实例
```



### 5.2 执行查询类的SQL语句

应用程序通过执行SQL语句来查询数据库的数据，需要按以下步骤执行：

1. 调用Connection的prepareStatement函数创建语句对象。

   ```
   var statement = conn.prepareStatement("select * from simpletest1 where id=?")
   ```

2. 调用Statement的query函数执行SQL语句，并获取数据。

   ```
   var id1 = "id1"
   statement.set<String>(1, id1)
   var queryResult = statement.query()
   var column1 = ""
   var column2 = ""
   while (queryResult.next()) {
   	column1 = queryResult.get<String>(1)
   	column2 = queryResult.get<String>(2)
   	println("${column1.value}, ${column2.value}");
   }
   statement.close()
   ```

   

### 5.3 执行更新类的SQL语句

应用程序通过执行SQL语句来更新数据库的数据，需要按以下步骤执行：

1. 调用Connection的prepareStatement函数创建语句对象。

   ```
   var statement = conn.prepareStatement("update simpletest1 set id=?")
   ```

2. 调用Statement的update函数执行SQL语句。

   ```
   var id1 = "id1"
   statement.set<String>(1, id1)
   var updateResult = statement.update()
   statement.close()
   ```

   

## 第6章 事务

### 6.1 相关原型

```
func createTransaction(): Transaction

public interface Transaction {
    func begin(): Unit                             # 开始数据库事务
    func commit(): Unit                            # 提交数据库事务
    func release(savePointName: String): Unit      # 销毁先前在当前事务中定义的保存点
    func rollback(): Unit                          # 从挂起状态回滚事务
    func rollback(savePointName: String): Unit     # 回滚事务至指定保存点名称
    func save(savePointName: String): Unit         # 在事务中创建一个指定名称的保存点，可用于回滚此保存点之后的事务
}
```



### 6.2 一个基础的事务示例

```
var transaction = conn.createTransaction()
transaction.begin()

// 插入第一条数据
var sql = "insert into simpletest1(id, updatetime, text1) values(?, ?, ?)"
var statement = conn.prepareStatement(sql)
var id = "testTransaction ${DateTime.now()}"
var updatetime = DateTime.now()
var text1 = "${id + " text1"}"

statement.set<String>(1, id)
statement.set<DateTime>(2, updatetime)
statement.set<String>(3, text1)
var updateresult = statement.update()
statement.close()

// 事务commit操作
transaction.commit()
```



### 6.3 包含保存点的事务示例

```
var transaction = conn.createTransaction()
transaction.begin()
// 插入第一条数据
var sql = "insert into simpletest1(id, updatetime, text1) values(?, ?, ?)"
var statement = conn.prepareStatement(sql)
var id = "testTransaction ${DateTime.now()}"
var updatetime = DateTime.now()
var text1 = "${id + " text1"}"

statement.set<String>(1, id)
statement.set<DateTime>(2, updatetime)
statement.set<String>(3, text1)
var updateresult = statement.update()

// 保存点
var savePointName = "savepoint1"
transaction.save(savePointName)

// 插入第二条数据
var id2 = "testTransaction2 ${DateTime.now()}"
var updatetime2 = DateTime.now()
var text2 = "${id2 + " text2"}"

statement.set<String>(1, id2)
statement.set<DateTime>(2, updatetime2)
statement.set<String>(3, text2)
updateresult = statement.update()
statement.close()

// 回滚到保存点1
transaction.rollback(savePointName)

// 事务commit操作
transaction.commit()
```



## 第7章 关闭连接

在使用数据库连接完成相应的数据操作后，需要关闭数据库连接。

关闭数据库连接有两种方式，一种是直接调用连接的close函数，一种是通过Try-with-resources表达式的方式自动关闭连接。

1. 通过close函数的方式。

   ```
   var conn = ds.connect()
   // 连接SQL处理
   conn.close()
   ```

2. Try-with-resources表达式的方式。

   ```
   try (conn = ds.connect()) {
     // 连接SQL处理
   }
   ```

   

## 第8章 日志管理

仓颉openGauss驱动程序支持使用日志记录来帮助解决在应用程序中使用openGauss驱动程序时的问题。

日志管理主要是通过调用opengauss.slog.Default()的属性和函数来完成，可以执行修改日志级别、把日志输出到文件等操作。

```
import stdx.log.*
import stdx.logger.*
import std.fs.*
import opengauss.slog.*
...

// 日志文件保存到C:\\output\\driver.log
var fl=File("C:\\output\\driver.log", OpenMode.Write)
let log = SimpleLogger(fl)
setDefault(log)
Default().level = LogLevel.TRACE
```



## 第9章 驱动常用参数参考

数据库驱动提供了一些连接配置，以便更好地适配不同的环境。

这些连接配置可以设置到连接串中，比如 opengauss://bes:password@192.168.1.100:5432/bes?sslmode=prefer&connection_timeout=5000&read_timeout=10000&write_timeout=10000

1. 是否开启ssl配置sslmode
   1. prefer  尝试用ssl连接，如果失败，那么使用普通socket连接
   2. require  使用ssl连接，失败则抛出异常
   3. disable  使用普通socket连接
2. 连接超时connection_timeout
   1. 发起网络连接最长等待时间。单位毫秒。
3. 读数据超时read_timeout
   1. 网络连接读取数据最长等待时间。单位毫秒。
4. 写数据超时write_timeout
   1. 网络连接写数据最长等待时间。单位毫秒。
5. 读缓冲区大小receive_buffer_size
   1. 网络连接SO_RCVBUF的大小。
6. 写缓冲区大小send_buffer_size
   1. 网络连接SO_SNDBUF的大小。
7. 集群连接的配置
   1. balance  均衡策略
      1. leastconn 最少连接（默认），即会选择当前驱动记录的连接最少的实例地址
      2. roundrobin 轮询，即轮流选择实例地址
   2. shuffle_addrs 是否打乱连接地址顺序。
      1. false 使用连接串中的地址顺序（默认），即遍历实例地址时，按照连接串中的顺序来遍历。
      2. true 打乱连接串中的地址顺序，即遍历实例地址时，不按照连接串中的顺序来遍历。
   3. priority_addrs 优先连接的实例地址。格式是逗号隔开的多个服务地址（ip:port,ip:port,...）

假设主备集群是192.168.0.10:5432（主） 192.168.0.11:5432（备）192.168.0.12:5432（备），使用最少连接的均衡策略，打乱连接串地址，优先连接两个备实例，那么连接串的配置是：

```
opengauss://bes:password@192.168.0.10:5432,192.168.0.11:5432,192.168.0.12:5432/bes?sslmode=disable&shuffle_addrs=false&balance=leastconn&shuffle_addrs=true&priority_addrs=192.168.0.11:5432,192.168.0.12:5432
```







