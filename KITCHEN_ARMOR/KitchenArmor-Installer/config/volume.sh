#!/bin/bash
set -euo pipefail
pa() { sudo -u kiosk env HOME=/home/kiosk XDG_RUNTIME_DIR=/run/kitchen-kiosk "$@"; }
SINK=$(pa pactl list short sinks | awk '$2 ~ /^alsa_output\.(platform-rt5640-sound|0)\./ {print $2; exit}')
[[ -n $SINK ]] || { echo 'ERROR: Speaker sink not found.' >&2; exit 1; }
volume=${1:-20%}
[[ $volume =~ ^([0-9]|[1-9][0-9]|100)%$ ]] || { echo 'Usage: volume.sh 0%-100%' >&2; exit 2; }
pa pactl set-default-sink "$SINK"
pa pactl set-sink-volume "$SINK" "$volume"
pa pactl set-sink-mute "$SINK" 0
pa pactl get-sink-volume "$SINK"
