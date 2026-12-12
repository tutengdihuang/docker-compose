# Harbor 容器镜像仓库部署说明

Harbor 是开源的容器镜像仓库，用于存储、管理和分发 Docker/OCI 镜像，可理解为团队内部的镜像管理平台。

## 版本信息

| 项目 | 值 |
|------|-----|
| Harbor 版本 | v2.14.6（官方 GitHub 最新稳定版） |
| 安装方式 | 官方 online installer |
| 部署目录 | `Linux/harbor/harbor/` |
| 数据目录 | `Linux/harbor/harbor/data/` |

## 启动

```bash
cd Linux/harbor/harbor
docker-compose up -d
```

> 注意：不要再次运行 `install.sh`，它会重新生成 `docker-compose.yml` 并覆盖掉针对本机环境的容器名修改。

## 停止

```bash
cd Linux/harbor/harbor
docker-compose down        # 停止并删除容器（保留数据）
docker-compose down -v     # 停止并删除容器及数据卷（慎用，会清空镜像仓库数据）
```

## 访问信息

| 项目 | 值 |
|------|-----|
| Web 管理界面 | http://192.168.1.131:8180 |
| 管理员账号 | admin |
| 管理员密码 | Harbor12345 |
| 数据库账号 | postgres |
| 数据库密码 | root123 |
| 镜像仓库地址 | 192.168.1.131:8180 |

> 首次登录后请及时在「系统管理 → 用户管理」中修改管理员密码。

## 组件说明

Harbor 由以下容器组成（通过内部网络 `harbor` 互联）：

| 容器名 | 镜像 | 作用 |
|--------|------|------|
| nginx | goharbor/nginx-photon | 反向代理，对外唯一入口（8180 端口） |
| harbor-core | goharbor/harbor-core | 核心服务，API、鉴权、项目管理 |
| harbor-portal | goharbor/harbor-portal | Web 管理界面 |
| registry | goharbor/registry-photon | 镜像存储服务 |
| registryctl | goharbor/harbor-registryctl | 镜像存储控制服务 |
| harbor-jobservice | goharbor/harbor-jobservice | 任务调度（镜像复制、GC 等） |
| harbor-db | goharbor/harbor-db | PostgreSQL 数据库 |
| harbor-redis | goharbor/redis-photon | Redis 缓存 |
| harbor-log | goharbor/harbor-log | 日志收集服务 |

## 端口说明

| 端口 | 用途 |
|------|------|
| 8180 | Harbor 对外访问端口（HTTP，映射自 nginx 容器的 8080） |

其余组件均在内部网络 `harbor` 中通信，不对外暴露端口。

## Docker 客户端使用

### 1. 配置 insecure registry（必做）

由于当前使用 HTTP 协议（未启用 HTTPS），Docker 默认拒绝访问，需要将 Harbor 加入可信仓库列表。

**macOS / Docker Desktop：**
1. 打开 Docker Desktop → Settings → Docker Engine
2. 在 JSON 配置中添加：

```json
{
  "insecure-registries": ["192.168.1.131:8180"]
}
```

3. 点击 Apply & Restart

### 2. 登录仓库

```bash
docker login 192.168.1.131:8180
# 用户名：admin
# 密码：Harbor12345
```

### 3. 推送镜像

```bash
# 先给镜像打上 Harbor 仓库的标签（格式：<仓库地址>/<项目名>/<镜像名>:<标签>）
docker tag my-image:latest 192.168.1.131:8180/library/my-image:latest

# 推送
docker push 192.168.1.131:8180/library/my-image:latest
```

### 4. 拉取镜像

```bash
docker pull 192.168.1.131:8180/library/my-image:latest
```

> `library` 是 Harbor 默认创建的项目（Project），也可在 Web 界面创建自定义项目。

## 注意事项

1. **HTTP 协议**：当前部署使用 HTTP，Harbor 未来版本可能弃用，生产环境建议启用 HTTPS。
2. **本机 IP**：`192.168.1.131` 是本机局域网 IP，若 IP 变化需修改 `harbor.yml` 中的 `hostname` 并重新生成配置。
3. **容器名冲突**：Redis 组件的容器名已改为 `harbor-redis`，避免与本机已有的 `redis` 容器冲突。
4. **数据持久化**：所有数据（镜像、数据库、配置）保存在 `data/` 目录，删除该目录会导致数据丢失。
5. **Apple Silicon**：镜像为 `linux/amd64`，在 arm64 上以模拟方式运行（性能略低但功能正常）。
