#!/bin/zsh
# usage: typeruns.sh OUTDIR RUNS INTERVAL_MS FIELD_X FIELD_Y COMPARE_X COMPARE_Y  (device points)
set -u
T=$(cd "$(dirname "$0")" && pwd)
UDID=${UDID:-E203D3F7-1E73-4B58-A9AE-9C889E1E6DCA}; X0=${X0:-556}; Y0=${Y0:-172}; SC=${SC:-0.736}; DISP=${DISP:-}
OUT=$1; RUNS=$2; IV=$3; FX=$4; FY=$5; CX=$6; CY=$7
mkdir -p $OUT
mac() { echo "$(( X0 + SC * $1 )) $(( Y0 + SC * $2 ))" }
shot() { xcrun simctl io $UDID screenshot $DISP --type=png $OUT/$1.png >/dev/null 2>&1 }
log() { echo "$(date +%H:%M:%S) $*" | tee -a $OUT/tap-log.txt }
osascript -e 'tell application "DeviceHub" to activate'; sleep 1
log "run start: $RUNS runs, 20 letters each, $IV ms per key"
$T/simtouch tap ${=$(mac $FX $FY)}; sleep 1.5
shot 00-focused
for i in $(seq 1 $RUNS); do
  n=$(printf %02d $i)
  word=$(LC_ALL=C tr -dc ${CHARS:-a-z} </dev/urandom | head -c 20)
  log "run $n type \"$word\""
  $T/guard.sh || exit 1; $T/simkey type "$word" $IV
  sleep 3
  shot $n-typed
  $T/simtouch tap ${=$(mac $CX $CY)}
  sleep 1.2
  shot $n-compared
  log "run $n compared"
done
log "run end"
