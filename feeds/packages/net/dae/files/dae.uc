#!/bin/sh

GS_URL="https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat"
GI_URL="https://github.com/Loyalsoldier/geoip/releases/latest/download/geoip-only-cn-private.dat"
AB_URL="https://github.com/nantayo/adblockfilters/releases/download/domain/adblockgeodata.dat"

RETRY=3
RETRY_WAIT=10
CHANGED=0

log() { logger -t dae.uc "$1"; }

fetch() {
    tmp="/tmp/dae.uc.${2##*/}"
    _n=1
    while [ $_n -le $RETRY ]; do
        if wget -q -T 30 -O "$tmp" "$1"; then
            if [ -f "$2" ] && cmp -s "$tmp" "$2"; then
                rm -f "$tmp"
                log "unchanged: ${2##*/}"
                return 0
            fi
            CHANGED=1
            cp "$tmp" "$2.part" && rm -f "$tmp" && mv "$2.part" "$2" && return 0
            rm -f "$tmp" "$2.part"
            return 1
        fi
        rm -f "$tmp"
        log "download failed (attempt $_n/$RETRY): $1"
        [ $_n -lt $RETRY ] && sleep $RETRY_WAIT
        _n=$((_n + 1))
    done
    return 1
}

log "update start"
fetch "$GS_URL" /usr/share/v2ray/geosite.dat || { log "geosite download failed after $RETRY attempts"; exit 1; }
fetch "$GI_URL" /usr/share/v2ray/geoip.dat   || { log "geoip download failed after $RETRY attempts"; exit 1; }
fetch "$AB_URL" /etc/dae/adblockgeodata.dat  || { log "adblock download failed after $RETRY attempts"; exit 1; }

if [ "$CHANGED" -eq 0 ]; then
    log "all unchanged, dae not restarted"
    exit 0
fi

if /etc/init.d/dae restart; then
    log "updated: geosite + geoip + adblock, dae restarted"
else
    log "downloads ok but dae restart failed"
    exit 1
fi
