#!/bin/sh
# Hold-SUPER cheatsheet: lists binds that have a description.
pidfile="$XDG_RUNTIME_DIR/keyhelp.pid"

hide() {
  [ -f "$pidfile" ] && kill "$(cat "$pidfile")" 2>/dev/null
  rm -f "$pidfile"
  pkill -f -- '--class=keyhelp' 2>/dev/null
}

render() {
  hyprctl binds -j | jq -r '
    def mods: [ (if .modmask % 2 >= 1 then "Shift" else empty end),
                (if (.modmask / 4 | floor) % 2 == 1 then "Ctrl" else empty end),
                (if (.modmask / 8 | floor) % 2 == 1 then "Alt" else empty end),
                (if (.modmask / 64 | floor) % 2 == 1 then "Super" else empty end) ];
    [ .[] | select(.description != "" and .release == false) ]
    | map((mods + [.key]) | join(" + ")) as $k | . as $b
    | [range(0; length)] | map("\($k[.])\t\($b[.].description)") | .[]' |
    awk -F'\t' '{ printf "  \033[38;2;169;188;203m%-22s\033[0m %s\n", $1, $2 }'
}

signature() {
  { hyprctl -j activewindow; hyprctl -j activeworkspace; hyprctl -j layers | jq -c '[.. | objects | select(has("namespace")) | .namespace]'; } | md5sum
}

timerfile="$XDG_RUNTIME_DIR/keyhelp.timer"
heldfile="$XDG_RUNTIME_DIR/keyhelp.held"

case "$1" in
  press)
    [ -f "$timerfile" ] && kill "$(cat "$timerfile")" 2>/dev/null
    touch "$heldfile"
    before=$(signature)
    ( sleep 0.5; [ "$(signature)" = "$before" ] && exec "$0" show ) &
    echo $! > "$timerfile"
    ;;
  release)
    [ -f "$timerfile" ] && kill "$(cat "$timerfile")" 2>/dev/null
    rm -f "$timerfile" "$heldfile"
    hide
    ;;
  show)
    [ -f "$heldfile" ] || exit 0
    hide
    n=$(render | wc -l)
    kitten panel --class=keyhelp --edge=center-sized --layer=overlay --focus-policy=not-allowed \
      --lines=$((n + 2)) --columns=48 \
      -o background=#16191c -o background_opacity=0.92 -o font_size=12 \
      sh -c "printf '\n'; hyprctl binds -j >/dev/null; $0 render; sleep 3600" &
    echo $! > "$pidfile"
    # Release may have landed while the panel was still starting.
    [ -f "$heldfile" ] || hide
    ;;
  hide) hide ;;
  render) render ;;
esac
