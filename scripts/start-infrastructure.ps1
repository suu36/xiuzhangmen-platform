# 修掌门三端全链路开发项目 - 基础设施启动脚本
# 基于完整的6A工作流分析成果

Write-Host "🚀 修掌门三端全链路开发项目 - 基础设施启动" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green
Write-Host ""

# 日志函数
function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Blue
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# 检查Docker是否安装
Write-Info "检查Docker安装状态..."
try {
    $dockerVersion = docker --version 2>$null
    if ($dockerVersion) {
        Write-Success "Docker已安装: $dockerVersion"
    } else {
        throw "Docker未安装"
    }
} catch {
    Write-Error "Docker未安装或未启动"
    Write-Host ""
    Write-Host "请先安装Docker Desktop：" -ForegroundColor Yellow
    Write-Host "1. 访问: https://www.docker.com/products/docker-desktop/" -ForegroundColor White
    Write-Host "2. 下载并安装Docker Desktop" -ForegroundColor White
    Write-Host "3. 启动Docker Desktop应用程序" -ForegroundColor White
    Write-Host "4. 重新运行此脚本" -ForegroundColor White
    Write-Host ""
    exit 1
}

# 检查Docker是否运行
Write-Info "检查Docker运行状态..."
try {
    $dockerInfo = docker info 2>$null
    if ($dockerInfo -and $dockerInfo -match "Server Version") {
        Write-Success "Docker正在运行"
    } else {
        throw "Docker未运行"
    }
} catch {
    Write-Error "Docker未运行"
    Write-Host ""
    Write-Host "请启动Docker Desktop应用程序" -ForegroundColor Yellow
    Write-Host "等待Docker引擎启动完成后再运行此脚本" -ForegroundColor White
    Write-Host ""
    exit 1
}

# 检查docker-compose.yml文件
Write-Info "检查项目配置文件..."
if (Test-Path "docker-compose.yml") {
    Write-Success "找到docker-compose.yml配置文件"
} else {
    Write-Error "未找到docker-compose.yml文件"
    Write-Host "请确保在项目根目录运行此脚本" -ForegroundColor Yellow
    exit 1
}

# 启动基础设施服务
Write-Info "启动基础设施服务..."
Write-Host "正在启动以下服务：" -ForegroundColor Cyan
Write-Host "- MySQL数据库 (端口: 3306)" -ForegroundColor White
Write-Host "- Redis缓存 (端口: 6379)" -ForegroundColor White
Write-Host "- ClickHouse分析数据库 (端口: 8123, 9000)" -ForegroundColor White
Write-Host "- Apache Pulsar消息队列 (端口: 8080, 6650)" -ForegroundColor White
Write-Host "- Kong API网关 (端口: 8000, 8001)" -ForegroundColor White
Write-Host "- Prometheus监控 (端口: 9090)" -ForegroundColor White
Write-Host "- Grafana可视化 (端口: 3000)" -ForegroundColor White
Write-Host ""

try {
    # 启动服务
    docker-compose up -d
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "基础设施服务启动成功！"
    } else {
        throw "服务启动失败"
    }
} catch {
    Write-Error "启动服务时发生错误: $_"
    Write-Host ""
    Write-Host "请检查：" -ForegroundColor Yellow
    Write-Host "1. Docker Desktop是否正常运行" -ForegroundColor White
    Write-Host "2. 端口是否被其他服务占用" -ForegroundColor White
    Write-Host "3. 系统资源是否充足" -ForegroundColor White
    Write-Host ""
    exit 1
}

# 等待服务启动
Write-Info "等待服务启动完成..."
Start-Sleep -Seconds 30

# 检查服务状态
Write-Info "检查服务状态..."
$containers = docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | Select-String "xiuzhangmen"

if ($containers) {
    Write-Success "服务状态检查完成："
    $containers | ForEach-Object {
        Write-Host "  $_" -ForegroundColor White
    }
} else {
    Write-Warning "未找到运行中的服务容器"
}

Write-Host ""
Write-Host "🎉 基础设施启动完成！" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green
Write-Host ""

# 显示访问信息
Write-Host "📋 服务访问地址：" -ForegroundColor Cyan
Write-Host ""
Write-Host "| 服务 | 地址 | 说明 |" -ForegroundColor White
Write-Host "|------|------|------|" -ForegroundColor White
Write-Host "| Grafana监控 | http://localhost:3000 | 用户名：admin，密码：admin123 |" -ForegroundColor White
Write-Host "| Kong API网关 | http://localhost:8000 | API代理服务 |" -ForegroundColor White
Write-Host "| Kong管理界面 | http://localhost:8001 | API网关管理 |" -ForegroundColor White
Write-Host "| Prometheus监控 | http://localhost:9090 | 监控数据查询 |" -ForegroundColor White
Write-Host "| Pulsar管理 | http://localhost:8080 | 消息队列管理 |" -ForegroundColor White
Write-Host ""

Write-Host "📋 数据库连接信息：" -ForegroundColor Cyan
Write-Host "- MySQL: localhost:3306 (root/root123456)" -ForegroundColor White
Write-Host "- Redis: localhost:6379" -ForegroundColor White
Write-Host "- ClickHouse: localhost:8123" -ForegroundColor White
Write-Host ""

Write-Host "📋 下一步操作：" -ForegroundColor Cyan
Write-Host "1. 访问 http://localhost:3000 查看监控面板" -ForegroundColor White
Write-Host "2. 开始后端开发: cd backend/user-service" -ForegroundColor White
Write-Host "3. 开始前端开发: cd frontend/c-app" -ForegroundColor White
Write-Host "4. 查看项目文档: README.md" -ForegroundColor White
Write-Host ""

Write-Host "🔧 常用命令：" -ForegroundColor Cyan
Write-Host "- 查看服务状态: docker ps" -ForegroundColor White
Write-Host "- 查看服务日志: docker-compose logs [服务名]" -ForegroundColor White
Write-Host "- 停止服务: docker-compose down" -ForegroundColor White
Write-Host "- 重启服务: docker-compose restart [服务名]" -ForegroundColor White
Write-Host ""

Write-Host "🎯 项目已基于完整的6A工作流正式启动！" -ForegroundColor Green
Write-Host ""

# 等待用户确认
Write-Host "按任意键继续..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
