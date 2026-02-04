# Eureka Server 快速启动

## 启动服务

```bash
cd Linux/Eureka
docker-compose up -d
```

## 访问地址

- **Eureka Dashboard**: http://localhost:8761

## 查看日志

```bash
docker-compose logs -f eureka-server
```

## 停止服务

```bash
docker-compose down
```

## 客户端配置示例

在 Spring Boot 应用的 `application.yml` 中配置：

```yaml
eureka:
  client:
    service-url:
      defaultZone: http://localhost:8761/eureka/
```

更多信息请查看 [README.md](README.md)

