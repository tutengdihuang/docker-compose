# TimescaleDB 基本信息

TimescaleDB 是构建在 PostgreSQL 之上的**时序数据库扩展**（Time-Series Database Extension）。它不是独立引擎，而是以插件形式运行在标准 PostgreSQL 中，因此既有时序场景的高写入/压缩/聚合能力，又保留完整的 SQL、事务、索引与 PostgreSQL 生态。

## 核心概念

| 概念 | 说明 |
|------|------|
| Hypertable（超表） | 普通表经 `create_hypertable()` 转换而来，按时间自动分区，对用户仍是一张普通表 |
| Chunk（分区块） | 超表底层真正存储数据的物理表，默认按 1 天一个 chunk 切分 |
| Time Partitioning | 分区维度，通常是 `TIMESTAMPTZ` 列，也支持「时间 + 空间」二级分区 |
| Compression（压缩） | 对历史 chunk 按列聚合压缩，通常可节省 90% 以上空间 |
| Retention Policy（保留策略） | 自动删除超过保留期的旧数据，如只保留 90 天 |
| Continuous Aggregate（连续聚合） | 物化的定时聚合结果（如 1 分钟降采样到 1 小时），自动增量刷新 |
| Data Missing / Fill Forward | 时序插值函数，用于补齐时间断点 |
| `time_bucket()` | 时序版 `GROUP BY` 分桶函数，比 `date_trunc` 更灵活 |

## 版本与部署信息

| 项目 | 值 |
|------|-----|
| 镜像 | `timescale/timescaledb:latest-pg17` |
| PostgreSQL | 17.11 |
| TimescaleDB 扩展 | 2.31.0 |
| 容器名 | `timescaledb` |
| 部署目录 | `Linux/timescaledb/` |
| 数据目录 | `Linux/timescaledb/data/`（宿主机挂载） |
| 对外端口 | `5439` → 容器 `5432` |
| 账号 / 密码 | `postgres` / `123456` |
| 健康检查 | `pg_isready -U postgres`，10s 间隔 |

> 宿主机 5432 已被本机原生 postgres 占用，因此本实例映射到 5439。

## 目录结构

```
Linux/timescaledb/
├── docker-compose.yml        # 服务定义（镜像、端口、卷、健康检查）
├── init/01-timescaledb.sql   # 首次启动自动 CREATE EXTENSION timescaledb
├── data/                     # 数据库文件持久化目录（勿手动删改）
├── timescaledb.sh            # start|stop|restart|status|logs|psql 管理脚本
├── run.md                    # 部署与运维操作说明
└── README.md                 # 本文件，基本概念
```

## 连接方式

```bash
# 容器内
./timescaledb.sh psql

# 宿主机 / 客户端
psql -h 127.0.0.1 -p 5439 -U postgres
# 密码：123456
```

## 最小可用示例

```sql
CREATE EXTENSION IF NOT EXISTS timescaledb;   -- 新库需要单独执行

-- 1. 建普通表并转换为超表
CREATE TABLE metrics (
  time   TIMESTAMPTZ NOT NULL,
  host   TEXT        NOT NULL,
  metric TEXT        NOT NULL,
  value  DOUBLE PRECISION
);
SELECT create_hypertable('metrics', 'time');

-- 2. 写入
INSERT INTO metrics VALUES
  (now(), 'web-01', 'cpu', 42.5),
  (now(), 'web-01', 'mem', 61.2);

-- 3. 时间分桶聚合
SELECT time_bucket('1 minute', time) AS bucket,
       host, avg(value)
FROM metrics
GROUP BY bucket, host
ORDER BY bucket DESC;

-- 4. 查看超表与 chunk 信息
SELECT hypertable_name, num_chunks, compression_enabled
FROM timescaledb_information.hypertables;
```

## 典型适用场景

- 监控指标存储（Prometheus 远端写入、自建 metrics 库）
- IoT / 传感器数据采集与分析
- 金融行情、K 线、交易明细
- 应用日志与事件流（结构化部分）
- 需要「关系型 + 时序」混合查询，且不想引入额外存储引擎的团队

## 使用建议

1. 时间列务必使用 `TIMESTAMPTZ`，避免时区导致的分区错乱。
2. 高频写入场景把 chunk 间隔调大（如 7 天）以减少 chunk 数量。
3. 历史数据开启压缩 + 保留策略，是本机长期运行的关键。
4. 建表时把高频过滤维度（如 `host`）作为二级空间分区键。
5. 本实例密码为默认弱口令，仅限本地开发；生产环境请修改 `docker-compose.yml` 中的 `POSTGRES_PASSWORD`。

## 进阶用法（均在本实例实测通过）

### 1. 压缩（Columnstore）

```sql
ALTER TABLE metrics SET (
  timescaledb.compress,
  timescaledb.compress_segmentby = 'host, metric',   -- 压缩分组键，查询过滤维度
  timescaledb.compress_orderby   = 'time DESC'       -- 组内排序键
);

-- 自动压缩策略（超过 7 天的 chunk 自动压缩）
SELECT add_compression_policy('metrics', INTERVAL '7 days');
-- 2.31 起新增等价的过程式 API，注意必须用 CALL
CALL add_columnstore_policy('metrics', after => INTERVAL '7 days', if_not_exists => true);
CALL remove_columnstore_policy('metrics', if_exists => true);

-- 手动压缩指定 chunk
SELECT compress_chunk(c) FROM show_chunks('metrics', older_than => INTERVAL '7 days') c;
```

**实测压缩率**（100 万行 `timestamptz + 2×text + double` 指标数据）：

| 指标 | 值 |
|------|-----|
| 压缩前 | 101,138,432 B（约 96.5 MB） |
| 压缩后 | 9,576,448 B（约 9.1 MB） |
| 节省 | **90.5%** |
| 压缩后可见行数 | 1,000,000（透明查询，SQL 无需改写） |

### 2. 保留策略

```sql
SELECT add_retention_policy('metrics', drop_after => INTERVAL '30 days');
SELECT remove_retention_policy('metrics', if_exists => true);   -- 参数名是 if_exists
```

### 3. 连续聚合（降采样）

```sql
CREATE MATERIALIZED VIEW metrics_1h
WITH (timescaledb.continuous) AS
SELECT time_bucket('1 hour', time) AS bucket, host, avg(value) AS avg_value
FROM metrics GROUP BY 1, 2;

SELECT add_continuous_aggregate_policy('metrics_1h',
  start_offset      => INTERVAL '3 hours',
  end_offset        => INTERVAL '1 hour',
  schedule_interval => INTERVAL '1 hour');
```

创建时默认会全量刷新一次，历史数据多时可用 `WITH NO DATA` + `CALL refresh_continuous_aggregate(...)` 异步刷新。

### 4. 空间二级分区

```sql
SELECT create_hypertable('sensors', 'time', chunk_time_interval => INTERVAL '1 day');
SELECT add_dimension('sensors', 'device', number_partitions => 4);   -- 时间 + 设备二维分区
```

### 5. 数据缺口补齐（gapfill / locf）

`time_bucket_gapfill` 在本版本**无法从 WHERE 推断边界**，必须显式传 `start` / `finish`：

```sql
SELECT device,
       time_bucket_gapfill(INTERVAL '1 hour', time,
                           start := now() - INTERVAL '2 days',
                           finish := now()) AS bucket,
       locf(avg(reading)) AS filled_reading
FROM sensors
WHERE time > now() - INTERVAL '2 days'
GROUP BY device, bucket
ORDER BY bucket DESC;
```

## 元数据与运维查询

```sql
-- 超表清单
SELECT hypertable_name, num_chunks, compression_enabled
FROM timescaledb_information.hypertables;

-- chunk 明细（is_compressed 在此视图，note: 无 compression_ratio 列）
SELECT chunk_name, range_start, is_compressed
FROM timescaledb_information.chunks
WHERE hypertable_name = 'metrics' ORDER BY range_start;

-- 空间占用
SELECT pg_size_pretty(hypertable_size('metrics'));
SELECT chunk_name, pg_size_pretty(total_bytes)
FROM chunks_detailed_size('metrics') ORDER BY chunk_name DESC;
SELECT * FROM hypertable_compression_stats('metrics');   -- 压缩前后字节数

-- 后台任务（TimescaleDB Background Worker）
SELECT job_id, application_name, schedule_interval FROM timescaledb_information.jobs;
SELECT js.job_id, j.application_name, js.last_run_status, js.total_runs
FROM timescaledb_information.job_stats js JOIN timescaledb_information.jobs j USING (job_id);
```

## 2.31.0 版本避坑

| 现象 | 原因 / 正确写法 |
|------|----------------|
| `SELECT add_columnstore_policy(...)` 报 "is a procedure" | 该组新 API 是存储过程，改用 `CALL add_columnstore_policy(...)` |
| `remove_retention_policy(..., if_not_exists => true)` 找不到函数 | 参数名是 `if_exists`（`add_*` 用 `if_not_exists`，`remove_*` 用 `if_exists`） |
| `chunks_detailed_size()` 查 `is_compressed` 报错 | 该函数只返回 `table_bytes/index_bytes/toast_bytes/total_bytes`，压缩状态查 `timescaledb_information.chunks` |
| `time_bucket_gapfill` 报 "missing ... could not infer finish" | 显式传入 `start` / `finish` 参数 |
| 查连续聚合时 `matview_name` 列不存在 | `timescaledb_information.continuous_aggregates` 里列名是 `view_name` |
| 新建库没有 `time_bucket()` 等函数 | 扩展是**库级**的，`init/01-timescaledb.sql` 只对 `postgres` 库生效，其他库需单独 `CREATE EXTENSION timescaledb` |

## 本实例验证记录

在 PostgreSQL 17.11 / TimescaleDB 2.31.0（arm64 原生）上实测，全部通过：

| 能力 | 验证方式 | 结果 |
|------|---------|------|
| 扩展自动加载 | 容器首次启动执行 `init/01-timescaledb.sql` | `pg_extension` 中为 2.31.0 |
| 超表创建 | `create_hypertable(..., chunk_time_interval => INTERVAL '7 days')` | 30 天数据切成 5 个 chunk |
| 时间分桶 | `time_bucket('1 minute'/'1 hour', time)` | 聚合结果正确 |
| 压缩策略 | `add_compression_policy` + 后台任务自动执行 | Columnstore Policy 任务 Success |
| 压缩率 | 100 万行基准数据 | 96.5 MB → 9.1 MB，节省 90.5% |
| 压缩后透明查询 | `count(*)` / `GROUP BY` on compressed hypertable | 1,000,000 行，SQL 无需改写 |
| 保留策略 | `add_retention_policy` / `remove_retention_policy` | 任务注册与注销正常 |
| 重排策略 | `add_reorder_policy` / `remove_reorder_policy` | 正常 |
| 连续聚合 | 1 小时降采样 + `add_continuous_aggregate_policy` | 自动刷新，结果正确 |
| 二级空间分区 | `add_dimension('sensors','device', 4)` | 时间 × 设备分区正常 |
| 超表建索引 | `CREATE INDEX ON metrics(...)` | 自动下发到各 chunk |
| gapfill / locf | 显式 `start` / `finish` | 缺口按前值填充 |
| 元数据视图 | `hypertables` / `chunks` / `jobs` / `job_stats` / `*_size` | 可用（列名见上节避坑表） |
| 宿主机连接 | `psql -h 127.0.0.1 -p 5439` | 正常 |
| 管理脚本 | `timescaledb.sh start / restart / status` | 重启后 healthy |

测试在独立数据库 `ts_doc_check` 中进行，结束后已 `DROP DATABASE`，主库 `postgres` 的用户表、超表、chunk、连续聚合、自定义后台任务均已复查为 0 残留。

## 相关文档

- 启停、备份、日志等运维操作见 [run.md](file:///Volumes/mac_data/code/go_code/docker-compose/Linux/timescaledb/run.md)
- 管理脚本用法见 [timescaledb.sh](file:///Volumes/mac_data/code/go_code/docker-compose/Linux/timescaledb/timescaledb.sh)
