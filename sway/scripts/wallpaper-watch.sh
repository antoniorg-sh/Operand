#!/usr/bin/env bash

dir=/home/socratech/Operand
pidfile="${XDG_RUNTIME_DIR:-/tmp}/wallpaper-watch.pid"

if [ -f "$pidfile" ]; then
  old=$(cat "$pidfile")
  if [ -n "$old" ] && [ "$old" != "$$" ]; then
    pkill -P "$old" 2>/dev/null
    kill "$old" 2>/dev/null
  fi
fi
echo "$$" > "$pidfile"

wanted() {
  swaymsg -t get_outputs -r 2>/dev/null | python3 -c '
import json, sys
outs = json.load(sys.stdin)
docked = any(o["name"] != "eDP-1" and o.get("active") for o in outs)
print("batman-bottom.jpeg" if docked else "batman.jpeg")
'
}

last=""

apply() {
  local img
  img=$(wanted)
  [ -z "$img" ] && return
  [ "$img" = "$last" ] && return
  swaymsg -- output eDP-1 bg "$dir/$img" fill >/dev/null 2>&1
  last="$img"
}

apply

while read -r _; do
  apply
done < <(swaymsg -t subscribe -m '["output"]' 2>/dev/null)
