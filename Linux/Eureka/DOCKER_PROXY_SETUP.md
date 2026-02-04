# Docker 代理配置说明

## 问题
Docker daemon 无法连接到 Docker Hub 拉取镜像，需要配置代理。

## 解决方案

### 方案一：在 Docker Desktop 中配置代理（推荐）

1. 打开 Docker Desktop
2. 点击设置（Settings/Preferences）
3. 选择 "Resources" → "Proxies"
4. 启用 "Manual proxy configuration"
5. 配置代理：
   - Web Server (HTTP): `http://127.0.0.1:7890`
   - Secure Web Server (HTTPS): `http://127.0.0.1:7890`
   - 如果需要 SOCKS5，可以配置：`socks5://127.0.0.1:7890`
6. 点击 "Apply & Restart"

### 方案二：配置 Docker daemon.json

在 macOS 上，Docker Desktop 的配置位于：
- `~/Library/Group Containers/group.com.docker/settings.json`

或者通过 Docker Desktop 的 UI 配置（推荐方案一）。

### 方案三：使用镜像加速器

配置 Docker 镜像加速器（在 Docker Desktop 中）：
1. 打开 Docker Desktop → Settings → Docker Engine
2. 添加以下配置：
```json
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com"
  ]
}
```
3. 点击 "Apply & Restart"

### 方案四：手动拉取镜像

如果代理已配置，可以手动拉取镜像：
```bash
export https_proxy=http://127.0.0.1:7890 http_proxy=http://127.0.0.1:7890
docker pull steeltoeoss/eureka-server:latest
```

然后运行：
```bash
cd Linux/Eureka
docker-compose up -d
```

