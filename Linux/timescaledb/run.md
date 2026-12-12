# TimescaleDB 单机部署

基于 PostgreSQL 17 的时序数据库 TimescaleDB，使用官方镜像 `timescale/timescaledb:latest-pg17` 单机部署。

## 版本信息

| 项目 | 值 |
|------|-----|
| 镜像 | `timescale/timescaledb:latest-pg17` |
| PostgreSQL 版本 | 17 |
| 部署目录 | `Linux/timescaledb/` |
| 数据目录 | `Linux/timescaledb/data/` |
| 容器名 | `timescaledb` |

## 启动

```shell
cd Linux/timescaledb
docker-compose up -d
```

## 停止

```shell
cd Linux/timescaledb
docker-compose down          # 停止并删除容器（保留数据）
docker-compose down -v       # 同时删除数据卷（慎用）
```

## 访问信息

| 项目 | 值 |
|------|-----|
| 地址 | `127.0.0.1:5439`（宿主机 5439 → 容器 5432） |
| 数据库 | `postgres` |
| 用户名 | `postgres` |
| 密码 | `123456` |

```shell
# 进入容器执行 psql
docker exec -it timescaledb psql -U postgres
```

> 宿主机 5432 已被本机 postgres 占用，因此对外映射为 5439，避免端口冲突。

## TimescaleDB 扩展

容器首次启动时会自动执行 `init/01-timescaledb.sql`，在 `postgres` 库中创建扩展。

已有数据库手动开启：

```sql
CREATE EXTENSION IF NOT EXISTS timescaledb;
```

验证：

```sql
\dx
SELECT extversion FROM pg_extension WHERE extname = 'timescaledb';
```

## 快速示例

```sql
-- 建表
CREATE TABLE conditions (
  time        TIMESTAMPTZ       NOT NULL,
  location    TEXT              NOT NULL,
  temperature DOUBLE PRECISION  NULL
);

-- 转换为超表（按时间分区）
SELECT create_hypertable('conditions', 'time');

-- 写入与查询
INSERT INTO conditions(time, location, temperature)
VALUES (NOW(), 'beijing', 26.5);

SELECT * FROM conditions ORDER BY time DESC LIMIT 10;
```

## 常用命令

```shell
# 一键管理脚本（start|stop|restart|status|logs|psql）
./timescaledb.sh start       # 启动并等待健康检查通过
./timescaledb.sh status      # 查看容器状态与版本
./timescaledb.sh restart     # 重启
./timescaledb.sh stop        # 停止并删除容器（数据保留）
./timescaledb.sh logs        # 跟踪日志
./timescaledb.sh psql        # 进入容器内 psql

# 等价的原生 docker-compose 命令
docker-compose ps
docker-compose logs -f timescaledb

# 备份
docker exec timescaledb pg_dump -U postgres postgres > backup.sql
```

## 说明

- 数据持久化到本目录 `./data`，删除该目录会导致数据丢失。
- 镜像自带 `shared_preload_libraries=timescaledb`，无需额外调参即可使用超表。
- 生产环境请修改 `POSTGRES_PASSWORD` 并启用 HTTPS/网络访问控制。
