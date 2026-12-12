# PostgreSQL

此配置运行 `postgres-local`，使用 PostgreSQL 18.6、本机端口 `5432`，数据保存在本目录的 `data/18/docker`。`data/` 已加入 `.gitignore`。

## 启动和检查

在 `Linux/postgresql` 目录执行：

```shell
docker compose up -d
docker compose ps
docker exec postgres-local pg_isready -U postgres
docker exec postgres-local psql -U postgres -Atqc 'SHOW server_version; SHOW data_directory;'
```

## 连接信息

- 地址：`127.0.0.1:5432`
- 用户名：`postgres`
- 密码：`postgres123`

已验证该账号密码可以通过 TCP 连接。修改 `POSTGRES_PASSWORD` 环境变量不会更改已有数据库用户的密码。

## 停止和日志

```shell
docker compose down
docker compose logs -f postgres-local
```

2026-11-04 从原 Docker 卷 `8773ab0232d82182698bc202746706a9590cec6d772dcc55526bcd78cafcbce6` 迁移到本地 `data/`。原卷暂时保留作为回退副本；确认无需回退后可单独清理。
