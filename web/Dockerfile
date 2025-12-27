# web/Dockerfile
FROM php:5.6-apache

ENV DEBIAN_FRONTEND=noninteractive

# ✅ Vá nguồn APT cho Debian Stretch (EOL) sang archive
RUN set -eux; \
  sed -i -e 's|deb.debian.org/debian|archive.debian.org/debian|g' \
         -e 's|security.debian.org/debian-security|archive.debian.org/debian-security|g' /etc/apt/sources.list; \
  # stretch-updates đã ngưng -> bỏ hẳn
  sed -i '/stretch-updates/d' /etc/apt/sources.list; \
  # bỏ kiểm tra hạn Release file
  printf 'Acquire::Check-Valid-Until "false";\nAcquire::AllowInsecureRepositories "true";\n' > /etc/apt/apt.conf.d/99no-check-valid; \
  apt-get -o Acquire::Check-Valid-Until=false update

# 🧰 Packages build + libs cần thiết
RUN apt-get install -y --no-install-recommends \
      git unzip zip ca-certificates wget build-essential pkg-config \
      libpng-dev libjpeg62-turbo-dev libfreetype6-dev \
      libxml2-dev libicu-dev zlib1g-dev libzip-dev \
  && rm -rf /var/lib/apt/lists/*

# 🖼️ GD cho PHP 5.6
RUN docker-php-ext-configure gd --with-jpeg-dir=/usr --with-freetype-dir=/usr \
  && docker-php-ext-install -j"$(nproc)" gd mysqli pdo pdo_mysql mbstring xml zip

# (Tuỳ chọn) mcrypt qua PECL — cho phép fail mà không dừng build
RUN set -e; \
  pecl channel-update pecl.php.net || true; \
  pecl install mcrypt-1.0.1 || echo "pecl mcrypt failed, skipping"; \
  docker-php-ext-enable mcrypt || true

# Bật mod_rewrite
RUN a2enmod rewrite

# (tuỳ chọn) đồng bộ UID
RUN usermod -u 1000 www-data || true

WORKDIR /var/www/html
EXPOSE 80
CMD ["apache2-foreground"]
