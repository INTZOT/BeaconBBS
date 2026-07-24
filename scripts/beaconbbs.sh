#!/usr/bin/env bash
# ============================================================
# BeaconBBS - Docker 管理脚本
# ============================================================
# 用法:
#   ./scripts/beaconbbs.sh setup     初始化环境 & 安装依赖
#   ./scripts/beaconbbs.sh start     启动所有服务
#   ./scripts/beaconbbs.sh stop      停止所有服务
#   ./scripts/beaconbbs.sh restart   重启所有服务
#   ./scripts/beaconbbs.sh shell     进入 PHP 容器
#   ./scripts/beaconbbs.sh composer  在容器内执行 Composer 命令
#   ./scripts/beaconbbs.sh flarum    在容器内执行 Flarum CLI
#   ./scripts/beaconbbs.sh build-js  编译前端 JS
#   ./scripts/beaconbbs.sh logs      查看日志
#   ./scripts/beaconbbs.sh status    查看服务状态
#   ./scripts/beaconbbs.sh clean     清理容器和数据卷
# ============================================================

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

log_info()  { echo -e "${CYAN}[INFO]${NC}  $*"; }
log_ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# ============================================================
# 子命令
# ============================================================

cmd_setup() {
    log_info "开始 BeaconBBS 环境初始化..."

    # 1. 构建 PHP 镜像
    log_info "构建 PHP 镜像..."
    docker compose build php

    # 2. 启动 MySQL + PHP
    log_info "启动 MySQL 和 PHP 服务..."
    docker compose up -d mysql php

    # 3. 等待 MySQL 就绪
    log_info "等待 MySQL 就绪..."
    sleep 8

    # 4. 安装 Composer 依赖
    log_info "安装 Composer 依赖..."
    docker compose exec -T php composer install --no-interaction --prefer-dist

    # 5. 清除缓存
    log_info "清除 Flarum 缓存..."
    docker compose exec -T php php flarum cache:clear 2>/dev/null || true

    # 6. 启动 Nginx
    log_info "启动 Nginx..."
    docker compose up -d nginx

    log_ok "环境初始化完成！"
    echo ""
    echo "  📍 访问地址: http://localhost:${APP_PORT:-8080}"
    echo "  🔧 管理后台: http://localhost:${APP_PORT:-8080}/admin"
    echo ""
    echo "  下一步: 打开浏览器访问上述地址，按页面引导完成 Flarum 安装。"
    echo "  数据库信息:"
    echo "    Host:     mysql"
    echo "    Database: ${DB_DATABASE:-beaconbbs}"
    echo "    User:     ${DB_USERNAME:-beaconbbs}"
    echo "    Password: ${DB_PASSWORD:-beaconbbs}"
    echo "    Prefix:   ${DB_PREFIX:-bb_}"
}

cmd_start() {
    log_info "启动 BeaconBBS 服务..."
    docker compose up -d
    log_ok "服务已启动 → http://localhost:${APP_PORT:-8080}"
}

cmd_stop() {
    log_info "停止 BeaconBBS 服务..."
    docker compose stop
    log_ok "服务已停止"
}

cmd_restart() {
    log_info "重启 BeaconBBS 服务..."
    docker compose restart
    log_ok "服务已重启"
}

cmd_shell() {
    log_info "进入 PHP 容器 shell..."
    docker compose exec php sh
}

cmd_composer() {
    if [ $# -eq 0 ]; then
        log_error "用法: ./scripts/beaconbbs.sh composer <命令>"
        echo "  示例: ./scripts/beaconbbs.sh composer require fof/links"
        exit 1
    fi
    docker compose exec php composer "$@"
}

cmd_flarum() {
    if [ $# -eq 0 ]; then
        log_error "用法: ./scripts/beaconbbs.sh flarum <命令>"
        echo "  示例: ./scripts/beaconbbs.sh flarum cache:clear"
        exit 1
    fi
    docker compose exec php php flarum "$@"
}

cmd_build_js() {
    log_info "编译前端 JS..."
    docker compose exec -T php sh -c "cd workbench/beaconbbs/js && npm install && npm run build" 2>/dev/null || {
        # 如果容器内没有 node，在宿主机编译
        log_warn "容器内无 Node，改为宿主机编译..."
        cd workbench/beaconbbs/js
        npm install
        npm run build
        cd "$ROOT_DIR"
    }
    log_ok "JS 编译完成"
}

cmd_logs() {
    docker compose logs -f --tail=100 "${@:-}"
}

cmd_status() {
    docker compose ps
}

cmd_clean() {
    log_warn "此操作将删除所有容器、数据卷和 MySQL 数据！"
    read -rp "确认继续? [y/N] " confirm
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        log_info "已取消"
        exit 0
    fi
    log_info "清理中..."
    docker compose down -v --remove-orphans
    log_ok "清理完成"
}

cmd_install_flarum() {
    log_info "执行 Flarum 命令行安装..."
    docker compose exec -T php php flarum install \
        --db-host=mysql \
        --db-port=3306 \
        --db-name="${DB_DATABASE:-beaconbbs}" \
        --db-user="${DB_USERNAME:-beaconbbs}" \
        --db-password="${DB_PASSWORD:-beaconbbs}" \
        --db-prefix="${DB_PREFIX:-bb_}" \
        --url="${FORUM_URL:-http://localhost:8080}" \
        --admin-username=admin \
        --admin-password=admin123 \
        --admin-email=admin@beaconbbs.com \
        --no-interaction
    log_ok "Flarum 安装完成！"
    echo "  管理员: admin@beaconbbs.com / admin123"
}

# ============================================================
# 命令分发
# ============================================================

# 加载 .env (静默)
if [ -f .env ]; then
    set -a && source .env && set +a
fi

case "${1:-}" in
    setup)       shift; cmd_setup "$@" ;;
    start)       shift; cmd_start "$@" ;;
    stop)        shift; cmd_stop "$@" ;;
    restart)     shift; cmd_restart "$@" ;;
    shell|sh)    shift; cmd_shell "$@" ;;
    composer)    shift; cmd_composer "$@" ;;
    flarum)      shift; cmd_flarum "$@" ;;
    build-js)    shift; cmd_build_js "$@" ;;
    logs)        shift; cmd_logs "$@" ;;
    status|ps)   shift; cmd_status "$@" ;;
    clean)       shift; cmd_clean "$@" ;;
    install)     shift; cmd_install_flarum "$@" ;;
    *)
        echo "BeaconBBS 管理脚本"
        echo ""
        echo "用法: $0 <command> [options]"
        echo ""
        echo "命令:"
        echo "  setup       初始化环境 & 安装依赖"
        echo "  start       启动所有服务"
        echo "  stop        停止所有服务"
        echo "  restart     重启所有服务"
        echo "  shell       进入 PHP 容器终端"
        echo "  composer    执行 Composer 命令"
        echo "  flarum      执行 Flarum CLI 命令"
        echo "  build-js    编译前端 JavaScript"
        echo "  install     Flarum 命令行安装"
        echo "  logs        查看实时日志"
        echo "  status      查看服务状态"
        echo "  clean       清理容器 & 数据卷"
        ;;
esac
