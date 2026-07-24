# BeaconBBS

基于 Flarum 1.8 深度定制的现代化社区论坛系统。

## 特性

- 基于 **Flarum 1.8** 核心，轻量、快速、响应式
- **深蓝品牌主题** — 自定义 Less 样式表覆盖全局配色
- **完整中文本地化** — 简体中文语言包 + 自定义翻译
- **Docker 一键部署** — PHP 8.3 / MySQL 8.0 / Nginx 三容器编排
- **模块化开发** — `workbench/beaconbbs/` 自定义扩展，方便二次开发

## 快速开始

### 环境要求

- Docker Desktop
- Node.js (用于前端开发)

### 本地开发

```bash
# 1. 构建并启动
docker compose build php
docker compose up -d

# 2. 安装依赖
docker compose exec php composer install

# 3. 发布前端资源
docker compose exec php php flarum assets:publish

# 4. 打开浏览器
open http://localhost:9080
```

### 管理脚本

```bash
bash scripts/beaconbbs.sh setup   # 一键初始化
bash scripts/beaconbbs.sh start   # 启动所有服务
bash scripts/beaconbbs.sh stop    # 停止
bash scripts/beaconbbs.sh shell   # 进入 PHP 容器
```

## 项目结构

```
BeaconBBS/
├── composer.json              # 主项目配置
├── extend.php                 # 站点扩展注册
├── flarum                     # CLI 入口
├── docker-compose.yml         # Docker 编排
├── docker/                    # Docker 配置
│   ├── Dockerfile             # PHP 8.3 镜像
│   ├── nginx/default.conf     # Nginx 配置
│   └── php/php.ini            # PHP 调优
├── public/                    # Web 根目录
├── workbench/beaconbbs/       # ★ 自定义扩展
│   ├── extend.php             # 扩展注册
│   ├── less/                  # 品牌主题 (Less)
│   ├── js/                    # 前端脚本
│   └── locale/                # 语言包
└── scripts/                   # 辅助脚本
```

## 技术栈

| 层级 | 技术 |
|------|------|
| 后端 | PHP 8.3, Flarum 1.8, Laravel |
| 前端 | Mithril.js, Less, Webpack |
| 数据库 | MySQL 8.0 |
| 部署 | Docker, Docker Compose, Nginx |

## License

MIT
