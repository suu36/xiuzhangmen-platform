# Docker Desktop 安装和启动指导

## 🐳 Docker Desktop 安装

### 系统要求
- Windows 10/11 64位专业版、企业版或教育版
- 至少4GB RAM
- 启用BIOS级硬件虚拟化支持

### 安装步骤

#### 1. 下载Docker Desktop
访问官方网站下载：https://www.docker.com/products/docker-desktop/

#### 2. 安装Docker Desktop
1. 双击下载的安装包
2. 按照安装向导完成安装
3. 安装完成后重启计算机
4. 启动Docker Desktop应用程序

#### 3. 验证安装
打开PowerShell或命令提示符，运行：
```bash
docker --version
docker-compose --version
```

如果显示版本信息，说明安装成功。

## 🚀 启动修掌门项目基础设施

### 1. 确保Docker Desktop运行
- 打开Docker Desktop应用程序
- 等待Docker引擎启动完成（状态显示为"Running"）

### 2. 启动基础设施服务
在项目根目录运行：
```bash
docker-compose up -d
```

### 3. 验证服务状态
```bash
# 查看容器状态
docker ps

# 查看服务日志
docker-compose logs

# 检查特定服务
docker-compose logs mysql
docker-compose logs redis
```

### 4. 访问服务
启动成功后，可通过以下地址访问各服务：

| 服务 | 地址 | 说明 |
|------|------|------|
| **Grafana监控** | http://localhost:3000 | 用户名：admin，密码：admin123 |
| **Kong API网关** | http://localhost:8000 | API代理服务 |
| **Kong管理界面** | http://localhost:8001 | API网关管理 |
| **Prometheus监控** | http://localhost:9090 | 监控数据查询 |
| **Pulsar管理** | http://localhost:8080 | 消息队列管理 |

### 5. 数据库连接信息
- **MySQL**：localhost:3306
  - 用户名：root，密码：root123456
  - 数据库：xiuzhangmen
- **Redis**：localhost:6379
- **ClickHouse**：localhost:8123

## 🔧 常见问题解决

### 1. Docker Desktop启动失败
**问题**：Docker Desktop无法启动
**解决**：
- 检查Windows版本是否支持
- 确保BIOS中启用了虚拟化
- 以管理员身份运行Docker Desktop

### 2. 端口冲突
**问题**：端口被占用
**解决**：
```bash
# 查看端口占用
netstat -ano | findstr :3306

# 停止冲突服务或修改docker-compose.yml中的端口映射
```

### 3. 容器启动失败
**问题**：容器无法启动
**解决**：
```bash
# 查看容器日志
docker-compose logs [服务名]

# 重启容器
docker-compose restart [服务名]

# 重新构建并启动
docker-compose up -d --build
```

### 4. 内存不足
**问题**：Docker容器内存不足
**解决**：
- 增加Docker Desktop内存限制
- 关闭不必要的容器
- 增加系统内存

## 📋 启动检查清单

- [ ] Docker Desktop已安装并运行
- [ ] 项目目录包含docker-compose.yml文件
- [ ] 在项目根目录执行docker-compose up -d
- [ ] 所有容器状态为"Up"
- [ ] 可以访问Grafana监控面板
- [ ] 数据库连接正常
- [ ] API网关服务正常

## 🎯 下一步操作

基础设施启动成功后，您可以：

1. **查看监控面板**：访问 http://localhost:3000 查看系统状态
2. **开始后端开发**：进入backend目录开始服务开发
3. **开始前端开发**：进入frontend目录开始应用开发
4. **配置CI/CD**：设置自动化构建部署流程

## 📞 技术支持

如果遇到问题，请：
1. 查看Docker Desktop日志
2. 检查容器状态和日志
3. 参考Docker官方文档
4. 联系项目技术支持团队

---

*本指导文档帮助您快速安装Docker Desktop并启动修掌门项目的基础设施服务。*
