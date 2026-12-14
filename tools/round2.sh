#!/bin/zsh
# usage: round2.sh OUTDIR   (env as batch.sh plus MX_jsw MX_jsws SETE_X SETE_Y SETABC_X SETABC_Y)
set -u
T=$(cd "$(dirname "$0")" && pwd)
OUT=$1; mkdir -p $OUT
mac() { echo "$(( X0 + SC * $1 )) $(( Y0 + SC * $2 ))" }
log() { echo "$(date +%H:%M:%S) $*" | tee -a $OUT/tap-log.txt }
mode() { osascript -e 'tell application "DeviceHub" to activate'; sleep 0.5; eval "mx=\$MX_$1"; $T/simtouch tap ${=$(mac $mx $MY)}; sleep 1.5; log "mode $1"; }
rec() { xcrun simctl io $UDID recordVideo $DISP --codec=h264 -f $OUT/$1.mp4 >/dev/null 2>&1 & echo $! }
stoprec() { kill -INT $1; sleep 3 }
p=$(rec jswrite-recording)
for i in 1 2 3; do mode jsw; $T/jscase.sh $OUT/jsw text-$i; done
for i in 1 2 3; do mode jsws; $T/jscase.sh $OUT/jsws secure-$i; done
stoprec $p
log "jswrite end"
