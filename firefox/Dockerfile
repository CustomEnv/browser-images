# Firefox + geckodriver behind the selenoid driver proxy (selenoid compatibility), as in the aerokube firefox image
ARG FIREFOX_VERSION
ARG DRIVER_VERSION
ARG SELENOID_VERSION=1.11.3

# helper binaries (download fileserver, clipboard daemon), as in aerokube images
FROM golang:1.22-bullseye AS go

WORKDIR /src

COPY common/fileserver /src/fileserver
COPY common/xseld /src/xseld

RUN \
    cd /src/fileserver && CGO_ENABLED=0 go build -ldflags="-s -w" -o /out/fileserver . && \
    cd /src/xseld && CGO_ENABLED=0 go build -ldflags="-s -w" -o /out/xseld .

FROM ubuntu:24.04

ARG FIREFOX_VERSION
ARG DRIVER_VERSION
ARG SELENOID_VERSION
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl tar xz-utils openssl iproute2 jq libnss3-tools \
        fluxbox xvfb x11-utils wmctrl x11vnc xsel pulseaudio \
        fonts-liberation fonts-dejavu-core \
        libasound2t64 libatk1.0-0t64 libdbus-1-3 libdbus-glib-1-2 libdrm2 libgbm1 libglib2.0-0t64 \
        libgtk-3-0t64 libnspr4 libnss3 libpango-1.0-0 libx11-6 libx11-xcb1 libxcb1 libxcomposite1 \
        libxdamage1 libxext6 libxfixes3 libxkbcommon0 libxrandr2 libxrender1 libxt6t64 \
    && rm -rf /var/lib/apt/lists/*

RUN \
    curl -fsSL -o /tmp/firefox.tar.xz \
        "https://download.mozilla.org/?product=firefox-${FIREFOX_VERSION}-ssl&os=linux64&lang=en-US" && \
    tar -xJf /tmp/firefox.tar.xz -C /opt && \
    ln -sf /opt/firefox/firefox /usr/bin/firefox && \
    rm -f /tmp/firefox.tar.xz && \
    firefox --version

RUN \
    curl -fsSL -o /tmp/geckodriver.tar.gz \
        "https://github.com/mozilla/geckodriver/releases/download/v${DRIVER_VERSION}/geckodriver-v${DRIVER_VERSION}-linux64.tar.gz" && \
    tar -xzf /tmp/geckodriver.tar.gz -C /usr/local/bin && \
    rm -f /tmp/geckodriver.tar.gz && \
    geckodriver --version

# selenoid serves the /wd/hub endpoint and starts geckodriver per session
RUN \
    curl -fsSL -o /usr/bin/selenoid \
        "https://github.com/aerokube/selenoid/releases/download/${SELENOID_VERSION}/selenoid_linux_amd64" && \
    chmod +x /usr/bin/selenoid && \
    selenoid --version

COPY --from=go /out/fileserver /usr/bin/fileserver
COPY --from=go /out/xseld /usr/bin/xseld
RUN chmod +x /usr/bin/fileserver /usr/bin/xseld

RUN \
    useradd --create-home --shell /bin/bash selenium && \
    mkdir -p /home/selenium/Downloads && \
    chown -R selenium:selenium /home/selenium && \
    echo "cookie-file = ~/.config/pulse/cookie" >> /etc/pulse/client.conf

# selenoid registers browsers by major.minor version, @@DRIVER_ARGS@@ is replaced in entrypoint.sh
RUN \
    major_minor="$(echo "${FIREFOX_VERSION}" | cut -d. -f1,2)" && \
    printf '{\n  "firefox": {\n    "default": "%s",\n    "versions": {\n      "%s": {\n        "image": ["/usr/bin/geckodriver"@@DRIVER_ARGS@@]\n      }\n    }\n  }\n}\n' \
        "$major_minor" "$major_minor" > /home/selenium/browsers.json && \
    chown selenium:selenium /home/selenium/browsers.json

COPY firefox/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

LABEL driver="geckodriver:${DRIVER_VERSION}" browser="firefox:${FIREFOX_VERSION}" selenoid="${SELENOID_VERSION}"

USER selenium
WORKDIR /home/selenium

ENV DBUS_SESSION_BUS_ADDRESS=/dev/null

EXPOSE 4444
ENTRYPOINT ["/entrypoint.sh"]
