# Redis 单机版集群模式配置说明

> **说明（已变更）：** `01-单机` 目录现已改为**普通单机**（`cluster-enabled no`），不再使用本文档中的集群槽位初始化。若需要 **Redis Cluster**，请使用 `../04-分片集群`。下文仅作历史参考。

## 概述

此配置曾为单机版 Redis 集群模式，自动将所有 16384 个哈希槽分配给单个节点，解决 "CLUSTERDOWN Hash slot not served" 错误。

## 配置说明

### 1. Redis 配置文件 (`redis/config/redis.conf`)

已启用以下配置：
- `cluster-enabled yes` - 启用集群模式
- `cluster-config-file nodes-6379.conf` - 集群配置文件

### 2. 自动初始化脚本 (`redis/scripts/init-cluster-slots.sh`)

脚本功能：
- 等待 Redis 服务启动
- 检查集群状态和槽位分配情况
- 如果槽位未完全分配，自动分配所有 16384 个槽位（0-16383）
- 如果槽位已分配完成，跳过初始化

### 3. Docker Compose 配置

包含两个服务：

#### redis 服务
- 主 Redis 服务
- 启用健康检查，确保服务就绪后再执行初始化

#### redis-init 服务
- 初始化服务，自动分配集群槽位
- 仅在首次启动或槽位未分配时执行
- 执行完成后自动退出（restart: "no"）

## 使用方法

### 启动服务

```bash
docker-compose -f docker-compose-redis.yml up -d
```

### 查看初始化日志

```bash
docker logs redis-init
```

### 检查集群状态

```bash
docker exec redis redis-cli -a 123456 CLUSTER INFO
```

### 查看节点信息

```bash
docker exec redis redis-cli -a 123456 CLUSTER NODES
```

## 工作原理

1. **启动顺序**：
   - Redis 服务先启动
   - 健康检查通过后，初始化服务开始执行

2. **槽位分配**：
   - 脚本检查当前槽位分配状态
   - 如果未分配完成，自动分配所有 16384 个槽位
   - 如果已分配完成，跳过分配（避免重复操作）

3. **持久化**：
   - 槽位分配信息保存在 `redis/data/nodes-6379.conf`
   - 重启后会自动加载，无需重新分配

## 注意事项

1. **单节点集群**：此配置为单节点集群模式，适用于开发测试环境
2. **生产环境**：生产环境建议使用多节点集群（至少 3 主 3 从）
3. **数据持久化**：集群配置会自动保存，重启后无需重新初始化
4. **密码**：默认密码为 `123456`，可在配置文件中修改

## 故障排查

### 如果初始化失败

1. 检查 Redis 是否正常启动：
   ```bash
   docker logs redis
   ```

2. 手动执行初始化脚本：
   ```bash
   docker exec redis /scripts/init-cluster-slots.sh
   ```

3. 手动分配槽位：
   ```bash
   docker exec redis sh -c 'for i in $(seq 0 16383); do redis-cli -a 123456 CLUSTER ADDSLOTS $i >/dev/null 2>&1; done'
   ```

### 重置集群配置

如果需要重置集群配置：

```bash
# 停止服务
docker-compose -f docker-compose-redis.yml down

# 删除集群配置文件
rm -f redis/data/nodes-6379.conf

# 重新启动
docker-compose -f docker-compose-redis.yml up -d
```



