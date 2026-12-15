#!/usr/bin/env bash
# Hides waybar over fullscreen windows; reveals it at the top screen edge.
visible=1
while :; do
  read -r hide y < <(
    cur=$(hyprctl cursorpos -j)
    mons=$(hyprctl monitors -j)
    wss=$(hyprctl workspaces -j)
    jq -rn --argjson c "$cur" --argjson m "$mons" --argjson w "$wss" '
      ($m | map(select($c.x >= .x and $c.x < .x + .width and $c.y >= .y and $c.y < .y + .height)) | .[0]) as $mon
      | if $mon == null then "0 999" else
          (($w | map(select(.id == $mon.activeWorkspace.id)) | .[0].hasfullscreen) // false) as $fs
          | "\(if $fs then 1 else 0 end) \($c.y - $mon.y | floor)"
        end')
  if [ "$hide" = 1 ]; then
    if [ "$visible" = 1 ]; then want=$((y <= 45 ? 1 : 0)); else want=$((y <= 2 ? 1 : 0)); fi
    delay=0.1
  else
    want=1
    delay=0.5
  fi
  if [ "$want" != "$visible" ]; then
    pkill -SIGUSR1 -x '\.waybar-wrapped|waybar'
    visible=$want
  fi
  sleep "$delay"
done
