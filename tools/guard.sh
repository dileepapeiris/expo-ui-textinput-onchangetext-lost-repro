#!/bin/zsh
# Exit the whole run unless DeviceHub is the frontmost app, so keystrokes never land in another window.
front=$(osascript -e 'tell application "System Events" to get name of first application process whose frontmost is true' 2>/dev/null)
if [[ "$front" != "DeviceHub" ]]; then
  echo "$(date +%H:%M:%S) ABORT: frontmost app is '$front', not DeviceHub" >&2
  pkill -f "batch.sh|batch17.sh|typeruns.sh|cases.sh|jscase.sh|round2.sh"
  exit 1
fi
