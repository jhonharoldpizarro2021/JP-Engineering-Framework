# syntax=docker/dockerfile:1.7

FROM composer:2 AS composer
FROM node:20-bookworm-slim AS node

FROM php:8.2-apache-bookworm

ENV DEBIAN_FRONTEND=noninteractive
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
ENV COMPOSER_ALLOW_SUPERUSER=1
ENV BAGISTO_VERSION=v2.3.19

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl \
        default-mysql-client \
        git \
        unzip \
        libcurl4-openssl-dev \
        libfreetype6-dev \
        libicu-dev \
        libjpeg62-turbo-dev \
        libonig-dev \
        libpng-dev \
        libzip-dev \
        util-linux \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        bcmath \
        calendar \
        curl \
        exif \
        gd \
        intl \
        mbstring \
        pcntl \
        pdo_mysql \
        zip \
    && a2enmod rewrite headers expires \
    && sed -ri \
        's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' \
        /etc/apache2/sites-available/*.conf \
        /etc/apache2/apache2.conf \
        /etc/apache2/conf-available/*.conf \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer /usr/bin/composer /usr/local/bin/composer
COPY --from=node /usr/local/ /usr/local/

WORKDIR /var/www/html

COPY docker/php/php.ini /usr/local/etc/php/conf.d/99-project.ini
COPY docker/app/docker-entrypoint.sh /usr/local/bin/jpef-service-store-entrypoint
COPY docker/app/healthcheck.sh /usr/local/bin/jpef-service-store-healthcheck
COPY docker/bootstrap/ /opt/jpef-bootstrap/

RUN chmod +x         /usr/local/bin/jpef-service-store-entrypoint         /usr/local/bin/jpef-service-store-healthcheck

ENTRYPOINT ["jpef-service-store-entrypoint"]
CMD ["apache2-foreground"]
