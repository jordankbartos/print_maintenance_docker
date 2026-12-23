FROM alpine:3.20

ENV SUPERCRONIC_VERSION=v0.2.52 \
    SUPERCRONIC_SHA1SUM=142ec4bf0bbea1aef833ff03a2e720734d3e6d3f \
    SUPERCRONIC=supercronic-linux-arm64

RUN apk add --no-cache ipptool curl tzdata \
    && curl -fsSLO "https://github.com/aptible/supercronic/releases/download/${SUPERCRONIC_VERSION}/${SUPERCRONIC}" \
    && echo "${SUPERCRONIC_SHA1SUM}  ${SUPERCRONIC}" | sha1sum -c - \
    && chmod +x "${SUPERCRONIC}" \
    && mv "${SUPERCRONIC}" /usr/local/bin/supercronic

COPY config/print-job.test /opt/print/print-job.test
COPY config/get-attrs.test /opt/print/get-attrs.test
COPY scripts/colortest.jpg /opt/print/colortest.jpg
COPY scripts/print.sh /usr/local/bin/print.sh
COPY config/crontab /opt/print/crontab

RUN chmod +x /usr/local/bin/print.sh

CMD ["/usr/local/bin/supercronic", "/opt/print/crontab"]
