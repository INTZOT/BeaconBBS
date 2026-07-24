<?php

/*
 * BeaconBBS - Web 入口
 *
 * 所有 HTTP 请求通过此文件路由到 Flarum。
 */

// PHP 最低版本
if (PHP_VERSION_ID < 80100) {
    http_response_code(500);
    echo 'BeaconBBS requires PHP 8.1 or higher.';
    exit(1);
}

// Composer autoloader
$autoload = __DIR__ . '/../vendor/autoload.php';
if (! file_exists($autoload)) {
    http_response_code(500);
    echo 'Dependencies not installed. Run: composer install';
    exit(1);
}

require $autoload;

// 启动 Flarum
$site = \Flarum\Foundation\Site::fromPaths([
    'base'    => __DIR__ . '/..',
    'public'  => __DIR__,
    'storage' => __DIR__ . '/../storage',
]);

$server = new \Flarum\Http\Server($site);
$server->listen();
