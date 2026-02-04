# Eureka Server - 服务注册与发现中心

## 📋 概述

Eureka 是 Netflix 开源的服务注册与发现组件，用于实现微服务架构中的服务注册与发现。

## 🚀 快速开始

### 配置 Docker 镜像加速器（首次使用）

如果无法拉取镜像，需要配置 Docker 镜像加速器：

**方法一：通过 Docker Desktop 配置（推荐）**
1. 打开 Docker Desktop
2. 点击设置图标 → **Docker Engine**
3. 在 JSON 配置中添加：
```json
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com",
    "https://ccr.ccs.tencentyun.com"
  ]
}
```
4. 点击 **Apply & Restart**

**方法二：使用配置脚本**
```bash
./setup_docker_mirror.sh
```

### 启动服务

```bash
cd Linux/Eureka
docker-compose up -d
```

### 访问地址

- **Eureka Dashboard**: http://localhost:8761
- **Eureka REST API**: http://localhost:8761/eureka/

## 📊 功能特性

- ✅ 服务注册：微服务启动时向 Eureka Server 注册
- ✅ 服务发现：客户端从 Eureka Server 获取服务列表
- ✅ 健康检查：定期检查服务实例的健康状态
- ✅ 服务续约：服务实例定期向 Eureka Server 发送心跳
- ✅ 服务下线：服务关闭时从 Eureka Server 注销

## 🔧 配置说明

### 环境变量

- `JAVA_OPTS`: JVM 参数，默认 `-Xmx512m -Xms512m`
- `TZ`: 时区设置，默认 `Asia/Shanghai`

### 端口说明

- **8761**: Eureka Server Web 界面和 REST API 端口

## 📝 使用示例

### 1. 查看注册的服务

访问 http://localhost:8761，在 Dashboard 中可以看到所有注册的服务实例。

### 2. 通过 REST API 查询服务

```bash
# 获取所有注册的应用
curl http://localhost:8761/eureka/apps

# 获取特定应用的信息
curl http://localhost:8761/eureka/apps/MY-SERVICE

# 获取所有实例
curl http://localhost:8761/eureka/apps/MY-SERVICE/instances
```

### 3. 客户端配置示例

#### Spring Boot 应用配置

在 `application.yml` 中配置：

```yaml
eureka:
  client:
    service-url:
      defaultZone: http://localhost:8761/eureka/
    register-with-eureka: true
    fetch-registry: true
  instance:
    prefer-ip-address: true
    lease-renewal-interval-in-seconds: 30
    lease-expiration-duration-in-seconds: 90
```

#### 添加依赖

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
</dependency>
```

#### 启用 Eureka Client

在启动类上添加注解：

```java
@SpringBootApplication
@EnableEurekaClient
public class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}
```

## 🛠️ 管理命令

### 启动服务

```bash
docker-compose up -d
```

### 停止服务

```bash
docker-compose down
```

### 查看日志

```bash
# 查看所有日志
docker-compose logs -f

# 查看 Eureka Server 日志
docker-compose logs -f eureka-server
```

### 重启服务

```bash
docker-compose restart eureka-server
```

### 查看服务状态

```bash
docker-compose ps
```

## 🔍 验证服务

### 检查 Eureka Server 是否运行

```bash
# 检查容器状态
docker ps | grep eureka-server

# 检查健康状态
curl http://localhost:8761/actuator/health

# 访问 Web 界面
curl http://localhost:8761
```

### 查看注册的服务

访问 http://localhost:8761，在 Dashboard 中可以看到：
- **Instances currently registered with Eureka**: 当前注册的服务实例
- **General Info**: Eureka Server 的通用信息
- **DS Replicas**: Eureka Server 副本信息

## 🔧 高级配置

### 配置 Eureka Server 集群

如果需要配置 Eureka Server 集群（高可用），可以：

1. 创建多个 Eureka Server 实例
2. 配置它们互相注册

示例配置：

```yaml
services:
  eureka-server-1:
    # ... 配置 ...
    environment:
      - EUREKA_CLIENT_SERVICE_URL_DEFAULTZONE=http://eureka-server-2:8761/eureka/
  
  eureka-server-2:
    # ... 配置 ...
    environment:
      - EUREKA_CLIENT_SERVICE_URL_DEFAULTZONE=http://eureka-server-1:8761/eureka/
```

### 自定义配置

如果需要自定义 Eureka Server 配置，可以：

1. 挂载配置文件到容器
2. 使用环境变量覆盖默认配置

## 🐛 故障排查

### Eureka Server 无法启动

```bash
# 查看日志
docker-compose logs eureka-server

# 检查端口占用
netstat -tulpn | grep 8761
# 或
lsof -i :8761
```

### 服务无法注册到 Eureka

1. 检查 Eureka Server 是否正常运行
2. 检查客户端配置中的 Eureka Server 地址是否正确
3. 检查网络连接：`ping eureka-server` 或 `curl http://localhost:8761`
4. 查看客户端日志，确认是否有连接错误

### 服务注册后立即下线

1. 检查服务实例的健康检查端点是否正常
2. 检查网络连接是否稳定
3. 检查服务实例的续约配置

## 📚 参考资源

- **Eureka 官方文档**: https://github.com/Netflix/eureka
- **Spring Cloud Netflix**: https://spring.io/projects/spring-cloud-netflix
- **Eureka REST API**: https://github.com/Netflix/eureka/wiki/Eureka-REST-operations

## 🎯 常见使用场景

1. **微服务注册与发现**: 微服务启动时注册到 Eureka，其他服务通过 Eureka 发现并调用
2. **负载均衡**: 结合 Ribbon 实现客户端负载均衡
3. **服务治理**: 监控服务实例的健康状态，自动剔除不健康的实例

---

**📝 最后更新**: 2025-11-27
**🔧 维护者**: 系统管理团队

