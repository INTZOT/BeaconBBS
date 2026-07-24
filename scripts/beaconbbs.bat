@echo off
REM ============================================================
REM BeaconBBS - Docker 管理脚本 (Windows Batch)
REM ============================================================
REM 双击运行或在 CMD 中执行:
REM   scripts\beaconbbs.bat setup     初始化环境
REM   scripts\beaconbbs.bat start     启动服务
REM   scripts\beaconbbs.bat stop      停止服务
REM   scripts\beaconbbs.bat restart   重启服务
REM   scripts\beaconbbs.bat shell     进入容器
REM ============================================================

setlocal enabledelayedexpansion
cd /d "%~dp0\.."

if "%~1"=="" goto :help

if /I "%~1"=="setup" (
    echo [INFO] 构建 PHP 镜像...
    docker compose build php
    echo [INFO] 启动 MySQL 和 PHP 服务...
    docker compose up -d mysql php
    echo [INFO] 等待 MySQL 就绪...
    timeout /t 8 /nobreak >nul
    echo [INFO] 安装 Composer 依赖...
    docker compose exec -T php composer install --no-interaction --prefer-dist
    echo [INFO] 清除缓存...
    docker compose exec -T php php flarum cache:clear 2>nul
    echo [INFO] 启动 Nginx...
    docker compose up -d nginx
    echo [OK] 环境初始化完成！访问 http://localhost:8080
    goto :eof
)

if /I "%~1"=="start" (
    docker compose up -d
    echo [OK] 服务已启动 → http://localhost:8080
    goto :eof
)

if /I "%~1"=="stop" (
    docker compose stop
    echo [OK] 服务已停止
    goto :eof
)

if /I "%~1"=="restart" (
    docker compose restart
    echo [OK] 服务已重启
    goto :eof
)

if /I "%~1"=="shell" (
    docker compose exec php sh
    goto :eof
)

if /I "%~1"=="composer" (
    docker compose exec php composer %2 %3 %4 %5 %6 %7 %8 %9
    goto :eof
)

if /I "%~1"=="flarum" (
    docker compose exec php php flarum %2 %3 %4 %5 %6 %7 %8 %9
    goto :eof
)

if /I "%~1"=="logs" (
    docker compose logs -f --tail=100
    goto :eof
)

if /I "%~1"=="status" (
    docker compose ps
    goto :eof
)

if /I "%~1"=="clean" (
    echo [WARN] 将删除所有容器和数据！
    set /p confirm="确认继续? [y/N] "
    if /I not "!confirm!"=="y" goto :eof
    docker compose down -v --remove-orphans
    echo [OK] 清理完成
    goto :eof
)

:help
echo BeaconBBS 管理脚本
echo.
echo 用法: %~nx0 ^<command^>
echo.
echo   setup     初始化环境 ^& 安装依赖
echo   start     启动所有服务
echo   stop      停止所有服务
echo   restart   重启所有服务
echo   shell     进入 PHP 容器终端
echo   composer  执行 Composer 命令
echo   flarum    执行 Flarum CLI 命令
echo   logs      查看实时日志
echo   status    查看服务状态
echo   clean     清理容器 ^& 数据卷
goto :eof
