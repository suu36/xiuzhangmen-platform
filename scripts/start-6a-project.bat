@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo.
echo 🚀 修掌门三端全链路开发项目 - 6A启动
echo ==================================
echo 基于：ALIGNMENT -^> ASSESS -^> DESIGN -^> ATOMIZE -^> APPROVE -^> AUTOMATE
echo.

:: 颜色定义
set "RED=[91m"
set "GREEN=[92m"
set "YELLOW=[93m"
set "BLUE=[94m"
set "NC=[0m"

:: 日志函数
:log_info
echo %BLUE%[INFO]%NC% %~1
goto :eof

:log_success
echo %GREEN%[SUCCESS]%NC% %~1
goto :eof

:log_warning
echo %YELLOW%[WARNING]%NC% %~1
goto :eof

:log_error
echo %RED%[ERROR]%NC% %~1
goto :eof

:: 检查依赖
call :log_info "检查系统依赖..."

:: 检查Docker
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    call :log_error "Docker未安装，请先安装Docker Desktop"
    pause
    exit /b 1
)

:: 检查Docker Compose
docker-compose --version >nul 2>&1
if %errorlevel% neq 0 (
    call :log_error "Docker Compose未安装，请先安装Docker Compose"
    pause
    exit /b 1
)

:: 检查Node.js
node --version >nul 2>&1
if %errorlevel% neq 0 (
    call :log_error "Node.js未安装，请先安装Node.js 18+"
    pause
    exit /b 1
)

:: 检查Java
java -version >nul 2>&1
if %errorlevel% neq 0 (
    call :log_error "Java未安装，请先安装Java 17+"
    pause
    exit /b 1
)

call :log_success "所有依赖检查通过"

:: 创建项目结构
call :log_info "创建项目目录结构..."

if not exist "backend" mkdir backend
if not exist "frontend" mkdir frontend
if not exist "infrastructure" mkdir infrastructure
if not exist "docs" mkdir docs
if not exist "scripts" mkdir scripts
if not exist "tests" mkdir tests

:: 创建后端服务目录
if not exist "backend\user-service" mkdir backend\user-service
if not exist "backend\order-service" mkdir backend\order-service
if not exist "backend\payment-service" mkdir backend\payment-service
if not exist "backend\master-service" mkdir backend\master-service
if not exist "backend\enterprise-service" mkdir backend\enterprise-service
if not exist "backend\message-service" mkdir backend\message-service
if not exist "backend\file-service" mkdir backend\file-service

:: 创建前端应用目录
if not exist "frontend\c-app" mkdir frontend\c-app
if not exist "frontend\b-app" mkdir frontend\b-app
if not exist "frontend\e-app" mkdir frontend\e-app
if not exist "frontend\admin-web" mkdir frontend\admin-web

:: 创建基础设施目录
if not exist "infrastructure\kubernetes" mkdir infrastructure\kubernetes
if not exist "infrastructure\terraform" mkdir infrastructure\terraform
if not exist "infrastructure\helm-charts" mkdir infrastructure\helm-charts
if not exist "infrastructure\monitoring" mkdir infrastructure\monitoring

:: 创建文档目录
if not exist "docs\6a-workflow" mkdir docs\6a-workflow
if not exist "docs\api" mkdir docs\api
if not exist "docs\architecture" mkdir docs\architecture
if not exist "docs\deployment" mkdir docs\deployment
if not exist "docs\development" mkdir docs\development

call :log_success "项目目录结构创建完成"

:: 启动Docker服务
call :log_info "启动基础设施服务..."

:: 检查Docker是否运行
docker info >nul 2>&1
if %errorlevel% neq 0 (
    call :log_error "Docker未运行，请启动Docker Desktop"
    pause
    exit /b 1
)

:: 启动Docker Compose服务
call :log_info "启动Docker Compose服务..."
docker-compose up -d

if %errorlevel% neq 0 (
    call :log_error "Docker Compose启动失败"
    pause
    exit /b 1
)

call :log_success "基础设施服务启动完成"

:: 等待服务启动
call :log_info "等待服务启动..."
timeout /t 30 /nobreak >nul

:: 检查服务状态
call :log_info "检查服务状态..."

:: 检查MySQL
docker exec xiuzhangmen-mysql mysqladmin ping -h localhost -u root -proot123456 >nul 2>&1
if %errorlevel% equ 0 (
    call :log_success "MySQL: 连接正常"
) else (
    call :log_warning "MySQL: 连接失败"
)

:: 检查Redis
docker exec xiuzhangmen-redis redis-cli ping >nul 2>&1
if %errorlevel% equ 0 (
    call :log_success "Redis: 连接正常"
) else (
    call :log_warning "Redis: 连接失败"
)

:: 检查Kong
curl -s http://localhost:8001/status >nul 2>&1
if %errorlevel% equ 0 (
    call :log_success "Kong API网关: 运行正常"
) else (
    call :log_warning "Kong API网关: 无法访问"
)

:: 检查Prometheus
curl -s http://localhost:9090/api/v1/status/config >nul 2>&1
if %errorlevel% equ 0 (
    call :log_success "Prometheus: 运行正常"
) else (
    call :log_warning "Prometheus: 无法访问"
)

:: 检查Grafana
curl -s http://localhost:3000/api/health >nul 2>&1
if %errorlevel% equ 0 (
    call :log_success "Grafana: 运行正常"
) else (
    call :log_warning "Grafana: 无法访问"
)

echo.
echo 🎉 6A项目启动完成！
echo ==================================
echo.
echo 📋 访问地址：
echo - 运营后台: http://localhost:3000
echo - API网关: http://localhost:8000
echo - Kong管理: http://localhost:8001
echo - Grafana: http://localhost:3000 (admin/admin123)
echo - Prometheus: http://localhost:9090
echo - Pulsar管理: http://localhost:8080
echo.
echo 📋 下一步操作：
echo 1. 查看项目文档: docs\ 目录
echo 2. 开始后端开发: backend\ 目录
echo 3. 开始前端开发: frontend\ 目录
echo 4. 配置基础设施: infrastructure\ 目录
echo.
echo 📋 项目已基于完整的6A工作流正式启动！
echo.

pause
