#!/bin/sh
case "$1/$2" in
    post/*)
        BIN=$(command -v aorus-fan || ([ -x /usr/bin/aorus-fan ] && echo /usr/bin/aorus-fan) || echo /usr/local/bin/aorus-fan)
        "$BIN" battery restore >/dev/null 2>&1 || true
        ;;
esac
