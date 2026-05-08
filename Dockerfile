ARG ALPINE_VERSION="3.23"
FROM alpine:${ALPINE_VERSION}

ARG ALPINE_VERSION
ARG VSFTPD_VERSION="3.0.5-r3"
ARG VERSION="0.0.0"
ARG TITLE="vsftpd"
ARG DESC="vsftpd on Alpine Linux"
ARG VCS_URL="https://github.com/kamaranl/docker-vsftpd"

LABEL \
    org.opencontainers.image.title="${TITLE}" \
    org.opencontainers.image.description="${DESC}" \
    org.opencontainers.image.version="${VERSION}" \
    org.opencontainers.image.authors="Kamaran Layne <kamaran@layne.dev>" \
    org.opencontainers.image.url="https://hub.docker.com/r/kamaranl/vsftpd" \
    org.opencontainers.image.source="${VCS_URL}" \
    org.opencontainers.image.licenses="MIT" \
    org.label-schema.name="${TITLE}" \
    org.label-schema.description="${DESC}" \
    org.label-schema.version="${VERSION}" \
    org.label-schema.vcs-url="${VCS_URL}" \
    org.label-schema.schema-version="1.0" \
    com.alpine.version="${ALPINE_VERSION}" \
    com.vsftpd.version="${VSFTPD_VERSION}"

ENV TZ="UTC" \
    USERS_FILE="/etc/vsftpd/users.list"

COPY docker-entrypoint.sh /docker-entrypoint.sh

RUN <<EOF
chmod +x /docker-entrypoint.sh
apk add --no-cache \
    bash \
    openssl \
    tini \
    tzdata \
    vsftpd=${VSFTPD_VERSION}
mkdir /var/ftp
touch /var/log/vsftpd.log /etc/vsftpd/users.list
EOF

COPY --chown=root:root vsftpd.conf.example /etc/vsftpd/vsftpd.conf

EXPOSE 21 30000-30010

VOLUME ["/var/ftp"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --start-interval=5s --retries=3 \
    CMD sh -c "echo -e 'QUIT' | nc -w 3 127.0.0.1 21 | grep -q '220' || exit 1"

ENTRYPOINT ["/sbin/tini", "--"]

CMD ["/docker-entrypoint.sh"]
