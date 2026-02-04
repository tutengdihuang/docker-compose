# Docker Daemon 代理配置

## 问题说明

环境变量 `export https_proxy=...` 只对 Docker 客户端有效，**Docker daemon 需要单独配置代理**。

## 解决方案：在 Docker Desktop 中配置代理

### macOS Docker Desktop 配置步骤：

1. **打开 Docker Desktop**
2. **点击右上角设置图标** (⚙️ Settings/Preferences)
3. **选择 "Resources" → "Proxies"**
4. **启用 "Manual proxy configuration"**
5. **配置代理信息：**
   - **Web Server (HTTP)**: `http://127.0.0.1:7890`
   - **Secure Web Server (HTTPS)**: `http://127.0.0.1:7890`
   - **No Proxy for**: `localhost,127.0.0.1,*.local`
6. **点击 "Apply & Restart"** 重启 Docker

### 配置完成后

运行以下命令启动 Eureka Server：

```bash
cd Linux/Eureka
docker-compose up -d
```

### 验证配置

配置完成后，Docker daemon 会使用代理拉取镜像，应该可以成功启动容器。

---

**注意**：如果仍然无法拉取镜像，可以考虑：
1. 配置 Docker 镜像加速器（见 `setup_docker_mirror.sh`）
2. 或者手动拉取镜像后再启动容器

