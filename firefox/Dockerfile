# Firefox + geckodriver: https://www.mozilla.org/firefox/ and https://github.com/mozilla/geckodriver/releases
ARG FIREFOX_VERSION
ARG DRIVER_VERSION

FROM ubuntu:24.04

ARG FIREFOX_VERSION
ARG DRIVER_VERSION
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl tar xz-utils \
        fluxbox xvfb x11-utils wmctrl \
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

RUN useradd --create-home --shell /bin/bash selenium

COPY firefox/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER selenium
WORKDIR /home/selenium

EXPOSE 4444
ENTRYPOINT ["/entrypoint.sh"]
