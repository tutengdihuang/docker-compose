# etcd Docker 部署说明

## 启动

```bash
docker-compose -f docker-compose-etcd.yml up -d
```

## 停止

```bash
docker-compose -f docker-compose-etcd.yml down
```

## 连接信息

| 项目 | 值 |
|------|-----|
| 镜像 | registry.cn-hangzhou.aliyuncs.com/google_containers/etcd:3.2.24 |
| 客户端地址 | http://localhost:2379 |
| 节点通信端口 | 2380 |
| 认证 | 无认证（当前为单机开发环境） |
| 节点名称 | default |

## etcdctl 常用命令

```bash
# 进入容器执行命令
docker exec -it etcd /bin/sh

# 检查集群健康状态
docker exec etcd etcdctl --endpoints=http://localhost:2379 cluster-health

# 写入数据
docker exec etcd etcdctl --endpoints=http://localhost:2379 set /test "hello"

# 读取数据
docker exec etcd etcdctl --endpoints=http://localhost:2379 get /test

# 列出所有键
docker exec etcd etcdctl --endpoints=http://localhost:2379 ls

# 删除数据
docker exec etcd etcdctl --endpoints=http://localhost:2379 rm /test

# 查看成员列表
docker exec etcd etcdctl --endpoints=http://localhost:2379 member list
```

## 环境变量配置

| 变量 | 说明 |
|------|------|
| TZ | Asia/Shanghai，时区设置 |

## 数据持久化

数据目录挂载路径：`./etcd/data:/etcd/data`

## 端口说明

| 端口 | 用途 |
|------|------|
| 2379 | 客户端访问端口（HTTP API / gRPC） |
| 2380 | 节点间通信端口（集群内部使用） |
| 4001 | 旧版客户端兼容端口（容器内部，未对外暴露） |
| 7001 | 旧版集群通信兼容端口（容器内部，未对外暴露） |
