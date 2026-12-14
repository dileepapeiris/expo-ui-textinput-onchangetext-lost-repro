#!/bin/zsh
# usage: jscase.sh OUTDIR LABEL   (env UDID X0 Y0 SC DISP FX FY CX CY SETE_X SETE_Y SETABC_X SETABC_Y)
# Types "abc" at 60 ms, then JS set '' and JS set 'abc', then Compare. The worklet must not run for the JS writes.
set -u
T=$(cd "$(dirname "$0")" && pwd)
OUT=$1; LABEL=$2; mkdir -p $OUT
mac() { echo "$(( X0 + SC * $1 )) $(( Y0 + SC * $2 ))" }
shot() { xcrun simctl io $UDID screenshot $DISP --type=png $OUT/$1.png >/dev/null 2>&1 }
log() { echo "$(date +%H:%M:%S) $*" | tee -a $OUT/tap-log.txt }
osascript -e 'tell application "DeviceHub" to activate'; sleep 0.5
$T/simtouch tap ${=$(mac $FX $FY)}; sleep 1.5
log "$LABEL type abc"; $T/guard.sh || exit 1; $T/simkey type abc 60; sleep 1.5; shot $LABEL-1-typed
log "$LABEL JS set ''"; $T/simtouch tap ${=$(mac $SETE_X $SETE_Y)}; sleep 1.5; shot $LABEL-2-set-empty
log "$LABEL JS set abc"; $T/simtouch tap ${=$(mac $SETABC_X $SETABC_Y)}; sleep 1.5; shot $LABEL-3-set-abc
$T/simtouch tap ${=$(mac $CX $CY)}; sleep 1.2; shot $LABEL-4-compared
log "$LABEL compared"
