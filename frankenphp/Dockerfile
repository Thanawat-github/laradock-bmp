ARG FRANKENPHP_VERSION=1-php8
FROM dunglas/frankenphp:${FRANKENPHP_VERSION}

LABEL maintainer="Laradock"

# FrankenPHP ships mlocati's install-php-extensions helper. Install the
# extensions a typical Laravel app needs; add more here as required.
# pecl.php.net is flaky (504 / "No releases available"), so retry; already-installed extensions are skipped.
RUN for i in 1 2 3 4 5; do \
      install-php-extensions \
        pdo_mysql \
        pdo_pgsql \
        redis \
        intl \
        zip \
        gd \
        bcmath \
        pcntl \
        opcache \
        exif \
      && exit 0; \
      echo "install-php-extensions: attempt $i failed, retrying..." >&2; \
      sleep 10; \
    done; \
    exit 1

# OPcache/JIT tuning for the Octane worker, see php.ini.
COPY ./php.ini /usr/local/etc/php/conf.d/zz-app.ini

# Run as the host user that owns the code (WORKSPACE_PUID/PGID, like workspace and php-worker), not root:
# files FrankenPHP writes (uploads, logs, caches) stay editable by the queue worker and the deploy, and a hole
# in the app does not get root over the mounted project. The binary may still listen on 80 and 443.
ARG PUID=1000
ARG PGID=1000

RUN getent group "${PGID}" >/dev/null || groupadd --gid "${PGID}" laradock; \
    getent passwd "${PUID}" >/dev/null || useradd --uid "${PUID}" --gid "${PGID}" --create-home --shell /bin/sh laradock; \
    setcap CAP_NET_BIND_SERVICE=+eip /usr/local/bin/frankenphp; \
    chown -R "${PUID}:${PGID}" /config/caddy /data/caddy

USER ${PUID}:${PGID}

WORKDIR /app
