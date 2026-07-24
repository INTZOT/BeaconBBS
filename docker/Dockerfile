# ============================================================
# BeaconBBS - PHP-FPM Dockerfile
# ============================================================
# 基于官方 PHP 镜像，安装 Flarum 所需全部扩展。
# ============================================================

FROM php:8.3-fpm-alpine

LABEL maintainer="BeaconBBS Team"
LABEL description="PHP-FPM container for BeaconBBS (Flarum) development"

# ---- 系统依赖 ----
RUN apk add --no-cache \
    # 基础工具
    bash \
    curl \
    git \
    unzip \
    # 图片处理
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    # 其他
    icu-dev \
    oniguruma-dev \
    libxml2-dev \
    libzip-dev \
    # Composer 需要
    openssh-client \
    && rm -rf /var/cache/apk/*

# ---- PHP 扩展 ----
RUN docker-php-ext-configure gd \
        --with-freetype \
        --with-jpeg \
    # tokenizer 是 PHP 内置扩展，无需单独安装
    && docker-php-ext-install -j$(nproc) \
        pdo_mysql \
        mysqli \
        gd \
        intl \
        mbstring \
        xml \
        zip \
        bcmath \
        opcache \
        exif \
        fileinfo \
        calendar \
    && docker-php-ext-enable opcache

# ---- Composer ----
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# ---- 工作目录 ----
WORKDIR /var/www/html

# ---- PHP 配置 ----
COPY docker/php/php.ini /usr/local/etc/php/conf.d/99-beaconbbs.ini

# ---- 权限 ----
# Flarum 需要 storage 和 public/assets 可写
RUN mkdir -p /var/www/html/storage /var/www/html/public/assets \
    && chown -R www-data:www-data /var/www/html

# ---- 健康检查 ----
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD php -v || exit 1

USER www-data

EXPOSE 9000

CMD ["php-fpm"]
