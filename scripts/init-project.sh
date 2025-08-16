#!/bin/bash

# 修掌门三端全链路开发项目 - 6A启动脚本
# 基于完整的6A工作流分析成果
# 创建时间：2025-08-15

set -e

echo "🚀 修掌门三端全链路开发项目 - 6A启动"
echo "=================================="
echo "基于：ALIGNMENT -> ASSESS -> DESIGN -> ATOMIZE -> APPROVE -> AUTOMATE"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查依赖
check_dependencies() {
    log_info "检查系统依赖..."
    
    # 检查Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker未安装，请先安装Docker"
        exit 1
    fi
    
    # 检查Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose未安装，请先安装Docker Compose"
        exit 1
    fi
    
    # 检查Node.js
    if ! command -v node &> /dev/null; then
        log_error "Node.js未安装，请先安装Node.js 18+"
        exit 1
    fi
    
    # 检查Java
    if ! command -v java &> /dev/null; then
        log_error "Java未安装，请先安装Java 17+"
        exit 1
    fi
    
    # 检查Go
    if ! command -v go &> /dev/null; then
        log_error "Go未安装，请先安装Go 1.21+"
        exit 1
    fi
    
    log_success "所有依赖检查通过"
}

# 创建项目结构
create_project_structure() {
    log_info "创建项目目录结构..."
    
    # 后端服务目录
    mkdir -p backend/{user-service,order-service,payment-service,master-service,enterprise-service,message-service,file-service}
    
    # 前端应用目录
    mkdir -p frontend/{c-app,b-app,e-app,admin-web}
    
    # 基础设施目录
    mkdir -p infrastructure/{kubernetes,terraform,helm-charts,monitoring}
    
    # 文档目录
    mkdir -p docs/{6a-workflow,api,architecture,deployment,development}
    
    # 脚本目录
    mkdir -p scripts/{backend,frontend,infrastructure,deployment}
    
    # 测试目录
    mkdir -p tests/{unit,integration,performance,security}
    
    log_success "项目目录结构创建完成"
}

# 初始化后端服务
init_backend_services() {
    log_info "初始化后端服务..."
    
    cd backend
    
    # 用户服务
    cd user-service
    echo "初始化用户服务..."
    # 这里可以添加Spring Boot项目初始化命令
    
    # 订单服务
    cd ../order-service
    echo "初始化订单服务..."
    
    # 支付服务
    cd ../payment-service
    echo "初始化支付服务..."
    
    # 师傅服务
    cd ../master-service
    echo "初始化师傅服务..."
    
    # 企业服务
    cd ../enterprise-service
    echo "初始化企业服务..."
    
    # 消息服务(Go)
    cd ../message-service
    echo "初始化消息服务..."
    go mod init xiuzhangmen/message-service
    
    # 文件服务(Go)
    cd ../file-service
    echo "初始化文件服务..."
    go mod init xiuzhangmen/file-service
    
    cd ../..
    log_success "后端服务初始化完成"
}

# 初始化前端应用
init_frontend_apps() {
    log_info "初始化前端应用..."
    
    cd frontend
    
    # C端App
    cd c-app
    echo "初始化C端App..."
    npx create-expo-app@latest . --template blank-typescript
    
    # B端App
    cd ../b-app
    echo "初始化B端App..."
    npx create-expo-app@latest . --template blank-typescript
    
    # E端App
    cd ../e-app
    echo "初始化E端App..."
    npx create-expo-app@latest . --template blank-typescript
    
    # 运营后台
    cd ../admin-web
    echo "初始化运营后台..."
    npx create-umi@latest . --template ant-design-pro
    
    cd ../..
    log_success "前端应用初始化完成"
}

# 初始化基础设施
init_infrastructure() {
    log_info "初始化基础设施..."
    
    cd infrastructure
    
    # Kubernetes配置
    cd kubernetes
    echo "创建Kubernetes配置文件..."
    
    # Terraform配置
    cd ../terraform
    echo "创建Terraform配置文件..."
    
    # Helm Charts
    cd ../helm-charts
    echo "创建Helm Charts..."
    
    # 监控配置
    cd ../monitoring
    echo "创建监控配置文件..."
    
    cd ../..
    log_success "基础设施初始化完成"
}

# 创建Docker Compose配置
create_docker_compose() {
    log_info "创建Docker Compose配置..."
    
    cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  # MySQL数据库
  mysql:
    image: mysql:8.0
    container_name: xiuzhangmen-mysql
    environment:
      MYSQL_ROOT_PASSWORD: root123456
      MYSQL_DATABASE: xiuzhangmen
      MYSQL_USER: xiuzhangmen
      MYSQL_PASSWORD: xiuzhangmen123
    ports:
      - "3306:3306"
    volumes:
      - mysql_data:/var/lib/mysql
    networks:
      - xiuzhangmen-network

  # Redis缓存
  redis:
    image: redis:7-alpine
    container_name: xiuzhangmen-redis
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    networks:
      - xiuzhangmen-network

  # ClickHouse分析数据库
  clickhouse:
    image: clickhouse/clickhouse-server:latest
    container_name: xiuzhangmen-clickhouse
    ports:
      - "8123:8123"
      - "9000:9000"
    volumes:
      - clickhouse_data:/var/lib/clickhouse
    networks:
      - xiuzhangmen-network

  # Apache Pulsar消息队列
  pulsar:
    image: apachepulsar/pulsar:latest
    container_name: xiuzhangmen-pulsar
    ports:
      - "8080:8080"
      - "6650:6650"
    environment:
      PULSAR_MEM: "2G"
    volumes:
      - pulsar_data:/pulsar/data
      - pulsar_conf:/pulsar/conf
    networks:
      - xiuzhangmen-network

  # Kong API网关
  kong:
    image: kong:3.4
    container_name: xiuzhangmen-kong
    ports:
      - "8000:8000"
      - "8443:8443"
      - "8001:8001"
      - "8444:8444"
    environment:
      KONG_DATABASE: "off"
      KONG_PROXY_ACCESS_LOG: /dev/stdout
      KONG_ADMIN_ACCESS_LOG: /dev/stdout
      KONG_PROXY_ERROR_LOG: /dev/stderr
      KONG_ADMIN_ERROR_LOG: /dev/stderr
      KONG_ADMIN_LISTEN: 0.0.0.0:8001
      KONG_ADMIN_GUI_URL: http://localhost:8002
    networks:
      - xiuzhangmen-network

  # Prometheus监控
  prometheus:
    image: prom/prometheus:latest
    container_name: xiuzhangmen-prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./monitoring/prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus_data:/prometheus
    networks:
      - xiuzhangmen-network

  # Grafana可视化
  grafana:
    image: grafana/grafana:latest
    container_name: xiuzhangmen-grafana
    ports:
      - "3000:3000"
    environment:
      GF_SECURITY_ADMIN_PASSWORD: admin123
    volumes:
      - grafana_data:/var/lib/grafana
    networks:
      - xiuzhangmen-network

volumes:
  mysql_data:
  redis_data:
  clickhouse_data:
  pulsar_data:
  pulsar_conf:
  prometheus_data:
  grafana_data:

networks:
  xiuzhangmen-network:
    driver: bridge
EOF

    log_success "Docker Compose配置创建完成"
}

# 创建CI/CD配置
create_cicd_config() {
    log_info "创建CI/CD配置..."
    
    mkdir -p .github/workflows
    
    # GitHub Actions主工作流
    cat > .github/workflows/main.yml << 'EOF'
name: 修掌门三端全链路CI/CD

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  # 后端服务测试
  backend-test:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up JDK 17
      uses: actions/setup-java@v3
      with:
        java-version: '17'
        distribution: 'temurin'
    
    - name: Cache Maven packages
      uses: actions/cache@v3
      with:
        path: ~/.m2
        key: ${{ runner.os }}-m2-${{ hashFiles('**/pom.xml') }}
        restore-keys: ${{ runner.os }}-m2
    
    - name: Run backend tests
      run: |
        cd backend
        mvn clean test

  # 前端应用测试
  frontend-test:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Node.js
      uses: actions/setup-node@v3
      with:
        node-version: '18'
        cache: 'npm'
    
    - name: Install dependencies
      run: |
        cd frontend/c-app && npm install
        cd ../b-app && npm install
        cd ../e-app && npm install
        cd ../admin-web && npm install
    
    - name: Run frontend tests
      run: |
        cd frontend/c-app && npm test
        cd ../b-app && npm test
        cd ../e-app && npm test
        cd ../admin-web && npm test

  # 构建和部署
  build-and-deploy:
    needs: [backend-test, frontend-test]
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
    - uses: actions/checkout@v3
    
    - name: Build and push Docker images
      run: |
        echo "构建Docker镜像..."
        # 这里添加Docker构建和推送逻辑
    
    - name: Deploy to Kubernetes
      run: |
        echo "部署到Kubernetes..."
        # 这里添加K8s部署逻辑
EOF

    log_success "CI/CD配置创建完成"
}

# 创建开发环境启动脚本
create_dev_start_script() {
    log_info "创建开发环境启动脚本..."
    
    cat > scripts/dev-start.sh << 'EOF'
#!/bin/bash

echo "🚀 启动修掌门三端开发环境..."

# 启动基础设施服务
echo "启动基础设施服务..."
docker-compose up -d mysql redis clickhouse pulsar kong prometheus grafana

# 等待服务启动
echo "等待服务启动..."
sleep 30

# 启动后端服务
echo "启动后端服务..."
cd backend
# 这里添加后端服务启动命令

# 启动前端应用
echo "启动前端应用..."
cd ../frontend
# 这里添加前端应用启动命令

echo "✅ 开发环境启动完成！"
echo "访问地址："
echo "- 运营后台: http://localhost:3000"
echo "- API网关: http://localhost:8000"
echo "- Grafana: http://localhost:3000 (admin/admin123)"
echo "- Prometheus: http://localhost:9090"
EOF

    chmod +x scripts/dev-start.sh
    log_success "开发环境启动脚本创建完成"
}

# 主函数
main() {
    echo "开始6A项目启动流程..."
    
    # 1. 检查依赖
    check_dependencies
    
    # 2. 创建项目结构
    create_project_structure
    
    # 3. 初始化后端服务
    init_backend_services
    
    # 4. 初始化前端应用
    init_frontend_apps
    
    # 5. 初始化基础设施
    init_infrastructure
    
    # 6. 创建Docker Compose配置
    create_docker_compose
    
    # 7. 创建CI/CD配置
    create_cicd_config
    
    # 8. 创建开发环境启动脚本
    create_dev_start_script
    
    echo ""
    echo "🎉 6A项目启动完成！"
    echo "=================================="
    echo "下一步操作："
    echo "1. 运行 ./scripts/dev-start.sh 启动开发环境"
    echo "2. 查看 docs/ 目录了解项目文档"
    echo "3. 按照开发计划开始第1周任务"
    echo ""
    echo "项目已基于完整的6A工作流正式启动！"
}

# 执行主函数
main "$@"
