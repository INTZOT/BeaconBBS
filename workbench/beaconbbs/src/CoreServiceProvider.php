<?php

/*
 * BeaconBBS Core - PHP Service Provider stub.
 *
 * 随着开发推进，可在此注册：
 *  - 自定义 API 路由
 *  - 中间件
 *  - 事件监听器
 *  - 数据迁移
 *  - 定时任务
 */

namespace BeaconBBS\Core;

use Flarum\Foundation\AbstractServiceProvider;

class CoreServiceProvider extends AbstractServiceProvider
{
    /**
     * {@inheritdoc}
     */
    public function register()
    {
        // 在此绑定服务到容器
        // $this->container->singleton(SomeService::class);
    }

    /**
     * {@inheritdoc}
     */
    public function boot()
    {
        // 在此注册事件监听、路由等
        // $this->container->make('events')->subscribe(SomeListener::class);
    }
}
