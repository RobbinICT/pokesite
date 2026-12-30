#!/bin/bash
# Updates a running docker install (e.g. the Pi) to the latest code:
# pulls, installs dependencies, rebuilds assets, migrates and clears the cache.
# Usage: bin/update.sh
set -e

cd "$(dirname "$0")/.."

# Docker needs root on the Pi; skip sudo when already root.
SUDO=""
if [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
fi
COMPOSE="$SUDO docker compose"

echo "> Pulling latest code..."
git pull --ff-only

echo "> Installing Composer dependencies..."
$COMPOSE exec -T php composer install --prefer-dist --no-progress --no-interaction

echo "> Installing npm dependencies..."
$COMPOSE exec -T php npm install

echo "> Building assets..."
$COMPOSE exec -T php npm run build

echo "> Running database migrations..."
$COMPOSE exec -T php php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration

echo "> Clearing cache..."
$COMPOSE exec -T php php bin/console cache:clear
# exec runs as root; hand var/ back to php-fpm's user like the entrypoint does.
$COMPOSE exec -T php chown -R www-data:www-data var

echo "> Done."
