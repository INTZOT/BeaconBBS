-- ============================================================
-- BeaconBBS - MySQL 初始化脚本
-- ============================================================
-- 容器首次启动时自动执行，创建数据库和字符集配置。
-- ============================================================

-- 确保数据库存在（Docker 环境变量已自动创建，此为双保险）
CREATE DATABASE IF NOT EXISTS beaconbbs
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- 授予权限
GRANT ALL PRIVILEGES ON beaconbbs.* TO 'beaconbbs'@'%';
FLUSH PRIVILEGES;

SELECT 'BeaconBBS database initialized.' AS status;
