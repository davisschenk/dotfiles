#!/bin/sh
# Closes popup-style utility windows when focus moves elsewhere, including to an empty workspace.
re='^(org\.pulseaudio\.pavucontrol|\.blueman-manager-wrapped|blueman-manager|nm-connection-editor)$'
sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

close_unfocused() {
  active=$(hyprctl activewindow -j | jq -r '.address // empty')
  hyprctl clients -j | jq -r --arg re "$re" --arg a "$active" \
    '.[] | select((.class | test($re)) and .address != $a) | .pid' |
    xargs -r kill
}

socat -u "UNIX-CONNECT:$sock" - | while IFS= read -r line; do
  case "$line" in
    activewindowv2'>>'*)
      # Empty address fires transiently while windows map; settle before deciding.
      [ "$line" = 'activewindowv2>>' ] && sleep 0.15
      close_unfocused
      ;;
  esac
done
