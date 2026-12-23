#!/bin/sh
# Starts FrankenPHP in the mode FRANKENPHP_MODE picks (laradock/.env, default in defaults.env):
#   classic  PHP boots the app for every request through public/index.php, like php-fpm.
#            Code changes show at once, nothing stays in memory between requests.
#   worker   Laravel Octane keeps the booted app in memory and serves every request from it.
#            Faster, but code changes need `php artisan octane:reload`.
# Both run the same Caddyfile (FRANKENPHP_CADDYFILE), which reads the mode through
# frankenphp-{classic,worker}.caddy and FRANKENPHP_INDEX.
set -eu

mode="${FRANKENPHP_MODE:-classic}"
caddyfile="${FRANKENPHP_CADDYFILE:-$PWD/laradock/frankenphp/Caddyfile.local}"
log_level="${FRANKENPHP_LOG_LEVEL:-WARN}"

case "$mode" in
    worker)
        export FRANKENPHP_INDEX=frankenphp-worker.php
        # Octane fills the CADDY_* variables of the Caddyfile itself.
        exec php artisan octane:frankenphp \
            --host=localhost \
            --port=443 \
            --https \
            --http-redirect \
            --caddyfile="$caddyfile" \
            --log-level="$log_level"
        ;;
    classic)
        export FRANKENPHP_INDEX=index.php
        # The variables Octane would set (StartFrankenPhpCommand), with the same values as above.
        export APP_BASE_PATH="$PWD"
        export APP_PUBLIC_PATH="$PWD/public"
        export CADDY_GLOBAL_OPTIONS=""
        export CADDY_EXTRA_CONFIG=""
        export CADDY_SERVER_ADMIN_HOST=localhost
        export CADDY_SERVER_ADMIN_PORT=2019
        export CADDY_SERVER_LOG_LEVEL="$log_level"
        export CADDY_SERVER_LOGGER=json
        export CADDY_SERVER_SERVER_NAME="https://localhost:443"
        export CADDY_SERVER_WORKER_DIRECTIVE=""
        export CADDY_SERVER_WATCH_DIRECTIVES=""
        export CADDY_SERVER_EXTRA_DIRECTIVES=""
        exec frankenphp run --config "$caddyfile" --adapter caddyfile
        ;;
    *)
        echo "FRANKENPHP_MODE must be classic or worker, not '$mode'" >&2
        exit 1
        ;;
esac
