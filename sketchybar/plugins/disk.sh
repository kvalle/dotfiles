#!/bin/bash

# Disk plugin — free space on the data volume, as percentage and GB.
# Colors: <100 GB free MID (yellow/orange), <20 GB free RED.
# Uses decimal GB (1 GB = 10^9 bytes) to match Finder. df's "available"
# excludes purgeable space, so the value can be lower than Finder shows.

set -u

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/plugins/common/helpers.sh"

sketchybar_handle_hover

# 1K blocks: total, used, available
read -r total_kb avail_kb < <(df -k /System/Volumes/Data 2>/dev/null | awk 'NR==2 {print $2, $4}')

if [[ -z "${total_kb:-}" || -z "${avail_kb:-}" ]] || (( total_kb <= 0 )); then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

free_pct=$(( avail_kb * 100 / total_kb ))
free_gb=$(( avail_kb * 1024 / 1000000000 ))

icon="󰆼"

sketchybar_theme_colors

if (( free_gb < 20 )); then
  icon_color="$RED"
elif (( free_gb < 100 )); then
  icon_color="$MID"
else
  icon_color="$FG"
fi

show=$(sketchybar_label_visible "$NAME" "off")
sketchybar_apply_label "$show" "$icon" "${free_pct}% / ${free_gb} GB" "$icon_color" "$icon_color"
