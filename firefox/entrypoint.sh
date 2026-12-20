#!/bin/bash
SCREEN_RESOLUTION=${SCREEN_RESOLUTION:-"1920x1080x24"}
DISPLAY_NUM=99
export DISPLAY=":$DISPLAY_NUM"

cp /home/selenium/browsers.json /tmp/browsers.json

clean() {
    if [ -n "$SELENOID_PID" ]; then
        kill -TERM "$SELENOID_PID"
    fi
    if [ -n "$XVFB_PID" ]; then
        kill -TERM "$XVFB_PID"
    fi
}

trap clean SIGINT SIGTERM

/usr/bin/xvfb-run -l -n "$DISPLAY_NUM" -s "-ac -screen 0 $SCREEN_RESOLUTION -noreset -listen tcp" \
    /usr/bin/fluxbox -display "$DISPLAY" -log /dev/null 2>/dev/null &
XVFB_PID=$!

retcode=1
until [ $retcode -eq 0 ]; do
    DISPLAY="$DISPLAY" wmctrl -m >/dev/null 2>&1
    retcode=$?
    if [ $retcode -ne 0 ]; then
        sleep 0.1
    fi
done

DISPLAY="$DISPLAY" /usr/bin/selenoid -conf /tmp/browsers.json -disable-docker \
    -timeout 1h -max-timeout 24h -capture-driver-logs &
SELENOID_PID=$!

wait
