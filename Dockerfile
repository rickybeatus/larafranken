# syntax=docker/dockerfile:1

# Use FrankenPHP base image
FROM dunglas/frankenphp:latest-php8.3

# Install required PHP extensions
RUN install-php-extensions \
    pdo_mysql \
    gd \
    intl \
    zip \
    opcache \
    redis

# Set working directory
WORKDIR /app

# Copy composer binary
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copy project files
COPY . .

# Install dependencies
RUN composer install --optimize-autoloader --no-dev

# Optimize Laravel for production
RUN php artisan config:cache && php artisan route:cache && php artisan view:cache

# Ensure correct permissions
RUN chown -R www-data:www-data /app/storage /app/bootstrap/cache

# Expose ports for HTTP/HTTPS
EXPOSE 80 443

# Default Caddyfile path (FrankenPHP uses Caddy)
# You can override this if you have your own Caddyfile in repo
COPY ./Caddyfile /etc/caddy/Caddyfile

# Run FrankenPHP (Caddy) server
CMD ["frankenphp", "run", "--config", "/etc/caddy/Caddyfile"]
