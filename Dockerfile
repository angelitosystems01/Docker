FROM php:8.3-fpm

RUN apt-get update && apt-get install -y \
    git curl unzip zip libpq-dev libzip-dev \
    libpng-dev libjpeg-dev libfreetype6-dev libonig-dev nodejs npm \
 && docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install pdo pdo_pgsql bcmath gd zip mbstring exif pcntl \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html
COPY . .

RUN composer install --no-dev --optimize-autoloader
RUN npm install && npm run build

RUN chown -R www-data:www-data storage bootstrap/cache public/build \
 && chmod -R 775 storage bootstrap/cache public/build

ENV APP_ENV=production
ENV APP_DEBUG=false
ENV APP_URL=https://canastaya.com

EXPOSE 9000
CMD ["php-fpm"]
