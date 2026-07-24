# Changelog

## [v1.0.0] - 2026-07-24

### Added
- 基于 Flarum 1.8.17 搭建项目骨架
- BeaconBBS 自定义品牌扩展 (`workbench/beaconbbs/`)
- 深蓝品牌色主题 (Less 样式覆盖)
- 简体中文语言包 (`flarum-lang/chinese-simplified`)
- Docker 三容器开发环境 (PHP 8.3 + MySQL 8.0 + Nginx)
- 管理脚本 `scripts/beaconbbs.sh` / `beaconbbs.bat`
- `.env` 环境配置模板
- `composer.json` 项目配置，依赖 flarum/core 等官方扩展
- `extend.php` 站点扩展入口
- `public/index.php` / `.htaccess` / `nginx.conf.example` 多 Web 服务器支持
- `docker/Dockerfile` 自定义 PHP 镜像（含 gd, intl, mbstring 等扩展）
- 自定义页脚、标题注入逻辑
- Git 版本管理初始化
