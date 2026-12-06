#!/bin/sh
# Prepares the Laravel app on first start, then starts Apache.
set -e
cd /var/www/html
export COMPOSER_ALLOW_SUPERUSER=1

# First run: create a fresh Laravel project if there is none yet.
if [ ! -f artisan ]; then
  echo ">> No Laravel app found in ./frontend, creating one (first run only)..."
  composer create-project laravel/laravel /tmp/app --no-interaction --prefer-dist
  cp -a /tmp/app/. /var/www/html/
fi

if [ ! -d vendor ]; then
  echo ">> Installing PHP dependencies..."
  composer install --no-interaction --prefer-dist
fi

[ -f .env ] || cp .env.example .env
grep -q '^APP_KEY=.\+' .env || php artisan key:generate --force

chown -R www-data:www-data storage bootstrap/cache
chmod -R ug+rwX storage bootstrap/cache

echo ">> Running database migrations..."
php artisan migrate --force

exec docker-php-entrypoint "$@"
