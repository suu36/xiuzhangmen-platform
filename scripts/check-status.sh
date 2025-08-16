#!/bin/bash

# 修掌门三端全链路开发项目 - 状态检查脚本
# 用于检查6A项目各组件运行状态

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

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

# 检查Docker容器状态
check_docker_containers() {
    log_info "检查Docker容器状态..."
    
    containers=(
        "xiuzhangmen-mysql"
        "xiuzhangmen-redis"
        "xiuzhangmen-clickhouse"
        "xiuzhangmen-pulsar"
        "xiuzhangmen-kong"
        "xiuzhangmen-prometheus"
        "xiuzhangmen-grafana"
    )
    
    all_running=true
    
    for container in "${containers[@]}"; do
        if docker ps --format "table {{.Names}}\t{{.Status}}" | grep -q "$container"; then
            status=$(docker ps --format "table {{.Names}}\t{{.Status}}" | grep "$container" | awk '{print $2}')
            log_success "$container: $status"
        else
            log_error "$container: 未运行"
            all_running=false
        fi
    done
    
    if [ "$all_running" = true ]; then
        log_success "所有Docker容器运行正常"
    else
        log_warning "部分Docker容器未运行，请检查docker-compose状态"
    fi
}

# 检查服务端口
check_service_ports() {
    log_info "检查服务端口状态..."
    
    ports=(
        "3306:MySQL"
        "6379:Redis"
        "8123:ClickHouse HTTP"
        "9000:ClickHouse Native"
        "8080:Pulsar Web"
        "6650:Pulsar Binary"
        "8000:Kong Proxy"
        "8001:Kong Admin"
        "9090:Prometheus"
        "3000:Grafana"
    )
    
    all_ports_ok=true
    
    for port_info in "${ports[@]}"; do
        port=$(echo $port_info | cut -d: -f1)
        service=$(echo $port_info | cut -d: -f2)
        
        if netstat -tuln 2>/dev/null | grep -q ":$port "; then
            log_success "$service ($port): 端口开放"
        else
            log_error "$service ($port): 端口未开放"
            all_ports_ok=false
        fi
    done
    
    if [ "$all_ports_ok" = true ]; then
        log_success "所有服务端口正常"
    else
        log_warning "部分服务端口未开放"
    fi
}

# 检查数据库连接
check_database_connections() {
    log_info "检查数据库连接状态..."
    
    # 检查MySQL连接
    if docker exec xiuzhangmen-mysql mysqladmin ping -h localhost -u root -proot123456 >/dev/null 2>&1; then
        log_success "MySQL: 连接正常"
    else
        log_error "MySQL: 连接失败"
    fi
    
    # 检查Redis连接
    if docker exec xiuzhangmen-redis redis-cli ping >/dev/null 2>&1; then
        log_success "Redis: 连接正常"
    else
        log_error "Redis: 连接失败"
    fi
    
    # 检查ClickHouse连接
    if curl -s http://localhost:8123/ping >/dev/null 2>&1; then
        log_success "ClickHouse: 连接正常"
    else
        log_error "ClickHouse: 连接失败"
    fi
}

# 检查API服务状态
check_api_services() {
    log_info "检查API服务状态..."
    
    # 检查Kong API网关
    if curl -s http://localhost:8001/status >/dev/null 2>&1; then
        log_success "Kong API网关: 运行正常"
    else
        log_error "Kong API网关: 无法访问"
    fi
    
    # 检查Pulsar管理接口
    if curl -s http://localhost:8080/admin/v2/clusters >/dev/null 2>&1; then
        log_success "Pulsar管理接口: 运行正常"
    else
        log_error "Pulsar管理接口: 无法访问"
    fi
}

# 检查监控服务状态
check_monitoring_services() {
    log_info "检查监控服务状态..."
    
    # 检查Prometheus
    if curl -s http://localhost:9090/api/v1/status/config >/dev/null 2>&1; then
        log_success "Prometheus: 运行正常"
    else
        log_error "Prometheus: 无法访问"
    fi
    
    # 检查Grafana
    if curl -s http://localhost:3000/api/health >/dev/null 2>&1; then
        log_success "Grafana: 运行正常"
    else
        log_error "Grafana: 无法访问"
    fi
}

# 检查项目文件结构
check_project_structure() {
    log_info "检查项目文件结构..."
    
    required_dirs=(
        "backend"
        "frontend"
        "infrastructure"
        "docs"
        "scripts"
        "tests"
    )
    
    required_backend_services=(
        "user-service"
        "order-service"
        "payment-service"
        "master-service"
        "enterprise-service"
        "message-service"
        "file-service"
    )
    
    required_frontend_apps=(
        "c-app"
        "b-app"
        "e-app"
        "admin-web"
    )
    
    all_structure_ok=true
    
    # 检查主要目录
    for dir in "${required_dirs[@]}"; do
        if [ -d "$dir" ]; then
            log_success "目录 $dir: 存在"
        else
            log_error "目录 $dir: 不存在"
            all_structure_ok=false
        fi
    done
    
    # 检查后端服务目录
    for service in "${required_backend_services[@]}"; do
        if [ -d "backend/$service" ]; then
            log_success "后端服务 $service: 存在"
        else
            log_warning "后端服务 $service: 不存在"
        fi
    done
    
    # 检查前端应用目录
    for app in "${required_frontend_apps[@]}"; do
        if [ -d "frontend/$app" ]; then
            log_success "前端应用 $app: 存在"
        else
            log_warning "前端应用 $app: 不存在"
        fi
    done
    
    if [ "$all_structure_ok" = true ]; then
        log_success "项目文件结构完整"
    else
        log_warning "项目文件结构不完整"
    fi
}

# 检查系统资源
check_system_resources() {
    log_info "检查系统资源状态..."
    
    # 检查CPU使用率
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    if (( $(echo "$cpu_usage < 80" | bc -l) )); then
        log_success "CPU使用率: ${cpu_usage}% (正常)"
    else
        log_warning "CPU使用率: ${cpu_usage}% (较高)"
    fi
    
    # 检查内存使用率
    memory_usage=$(free | grep Mem | awk '{printf "%.1f", $3/$2 * 100.0}')
    if (( $(echo "$memory_usage < 85" | bc -l) )); then
        log_success "内存使用率: ${memory_usage}% (正常)"
    else
        log_warning "内存使用率: ${memory_usage}% (较高)"
    fi
    
    # 检查磁盘使用率
    disk_usage=$(df / | tail -1 | awk '{print $5}' | cut -d'%' -f1)
    if [ "$disk_usage" -lt 90 ]; then
        log_success "磁盘使用率: ${disk_usage}% (正常)"
    else
        log_warning "磁盘使用率: ${disk_usage}% (较高)"
    fi
}

# 生成状态报告
generate_status_report() {
    log_info "生成6A项目状态报告..."
    
    report_file="status-report-$(date +%Y%m%d-%H%M%S).txt"
    
    {
        echo "修掌门三端全链路开发项目 - 状态报告"
        echo "生成时间: $(date)"
        echo "=================================="
        echo ""
        
        echo "1. Docker容器状态:"
        docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep xiuzhangmen
        echo ""
        
        echo "2. 服务端口状态:"
        netstat -tuln | grep -E ":(3306|6379|8123|9000|8080|6650|8000|8001|9090|3000)"
        echo ""
        
        echo "3. 系统资源状态:"
        echo "CPU使用率: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}')"
        echo "内存使用率: $(free | grep Mem | awk '{printf "%.1f%%", $3/$2 * 100.0}')"
        echo "磁盘使用率: $(df / | tail -1 | awk '{print $5}')"
        echo ""
        
        echo "4. 项目文件结构:"
        find . -type d -name "*service*" -o -name "*app*" | head -20
        echo ""
        
    } > "$report_file"
    
    log_success "状态报告已生成: $report_file"
}

# 主函数
main() {
    echo "🔍 修掌门三端全链路开发项目 - 状态检查"
    echo "=================================="
    echo ""
    
    # 检查Docker容器状态
    check_docker_containers
    echo ""
    
    # 检查服务端口
    check_service_ports
    echo ""
    
    # 检查数据库连接
    check_database_connections
    echo ""
    
    # 检查API服务状态
    check_api_services
    echo ""
    
    # 检查监控服务状态
    check_monitoring_services
    echo ""
    
    # 检查项目文件结构
    check_project_structure
    echo ""
    
    # 检查系统资源
    check_system_resources
    echo ""
    
    # 生成状态报告
    generate_status_report
    echo ""
    
    echo "✅ 状态检查完成！"
    echo "如需启动项目，请运行: ./scripts/dev-start.sh"
    echo "如需查看详细报告，请查看生成的status-report文件"
}

# 执行主函数
main "$@"
