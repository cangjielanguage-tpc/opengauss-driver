package sqlpool

interface db <: Resource {
    /*
     * 尝试连通数据库。如果失败会抛出异常
     */
    func ping(): Option<Unit>
}
