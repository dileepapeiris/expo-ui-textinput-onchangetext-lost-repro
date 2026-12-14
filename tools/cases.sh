#!/bin/zsh
# usage: cases.sh OUTDIR LABEL TEXT INTERVAL_MS FIELD_X FIELD_Y COMPARE_X COMPARE_Y  (device points)
# Types TEXT once at normal speed into the focused field, then presses Compare.
set -u
T=$(cd "$(dirname "$0")" && pwd)
UDID=${UDID:-E203D3F7-1E73-4B58-A9AE-9C889E1E6DCA}; X0=${X0:-556}; Y0=${Y0:-172}; SC=${SC:-0.736}; DISP=${DISP:-}
OUT=$1; LABEL=$2; TEXT=$3; IV=$4; FX=$5; FY=$6; CX=$7; CY=$8
mkdir -p $OUT
mac() { echo "$(( X0 + SC * $1 )) $(( Y0 + SC * $2 ))" }
shot() { xcrun simctl io $UDID screenshot $DISP --type=png $OUT/$1.png >/dev/null 2>&1 }
log() { echo "$(date +%H:%M:%S) $*" | tee -a $OUT/tap-log.txt }
osascript -e 'tell application "DeviceHub" to activate'; sleep 1
$T/simtouch tap ${=$(mac $FX $FY)}; sleep 1.5
log "$LABEL type \"$TEXT\" at $IV ms per key"
$T/guard.sh || exit 1; $T/simkey type "$TEXT" $IV
sleep 2
shot $LABEL-typed
$T/simtouch tap ${=$(mac $CX $CY)}
sleep 1.2
shot $LABEL-compared
log "$LABEL compared"
