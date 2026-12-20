# Chrome + ChromeDriver from Chrome for Testing: https://googlechromelabs.github.io/chrome-for-testing/
ARG CHROME_VERSION

FROM ubuntu:24.04

ARG CHROME_VERSION
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl unzip \
        fluxbox xvfb x11-utils wmctrl \
        fonts-liberation fonts-dejavu-core \
        libasound2t64 libatk-bridge2.0-0t64 libatk1.0-0t64 libcairo2 libcups2t64 libdbus-1-3 libdrm2 \
        libgbm1 libglib2.0-0t64 libnspr4 libnss3 libpango-1.0-0 libx11-6 libxcb1 libxcomposite1 \
        libxdamage1 libxext6 libxfixes3 libxkbcommon0 libxrandr2 libxshmfence1 libxss1 \
    && rm -rf /var/lib/apt/lists/*

RUN \
    curl -fsSL -o /tmp/chrome.zip \
        "https://storage.googleapis.com/chrome-for-testing-public/${CHROME_VERSION}/linux64/chrome-linux64.zip" && \
    curl -fsSL -o /tmp/chromedriver.zip \
        "https://storage.googleapis.com/chrome-for-testing-public/${CHROME_VERSION}/linux64/chromedriver-linux64.zip" && \
    unzip -q /tmp/chrome.zip -d /opt && \
    unzip -q /tmp/chromedriver.zip -d /opt && \
    ln -sf /opt/chrome-linux64/chrome /usr/bin/google-chrome && \
    ln -sf /opt/chromedriver-linux64/chromedriver /usr/bin/chromedriver && \
    rm -f /tmp/chrome.zip /tmp/chromedriver.zip && \
    google-chrome --version && chromedriver --version

# the same setup as the selenoid chrome images: sandbox binary and managed policies
# (Chrome for Testing ships it as chrome_sandbox since 159, previously chrome-sandbox)
RUN \
    sandbox="$(ls /opt/chrome-linux64/chrome[-_]sandbox 2>/dev/null | head -n1)" && \
    if [ -n "$sandbox" ]; then chown root:root "$sandbox" && chmod 4755 "$sandbox"; fi && \
    mkdir -p /etc/opt/chrome/policies/managed && \
    echo '{"ComponentUpdatesEnabled": false}' > /etc/opt/chrome/policies/managed/policies.json

RUN useradd --create-home --shell /bin/bash selenium

COPY chrome/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER selenium
WORKDIR /home/selenium

ENV DBUS_SESSION_BUS_ADDRESS=/dev/null

EXPOSE 4444
ENTRYPOINT ["/entrypoint.sh"]
