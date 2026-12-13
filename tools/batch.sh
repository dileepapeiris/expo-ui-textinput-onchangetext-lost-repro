#!/bin/zsh
# usage: batch.sh OUTDIR   (env UDID X0 Y0 SC DISP, mode button x positions MX_text etc, FX FY CX CY)
set -u
T=$(cd "$(dirname "$0")" && pwd)
OUT=$1; mkdir -p $OUT
mac() { echo "$(( X0 + SC * $1 )) $(( Y0 + SC * $2 ))" }
log() { echo "$(date +%H:%M:%S) $*" | tee -a $OUT/tap-log.txt }
mode() { osascript -e 'tell application "DeviceHub" to activate'; sleep 0.5; eval "mx=\$MX_$1"; $T/simtouch tap ${=$(mac $mx $MY)}; sleep 1.5; log "mode $1"; }
rec() { xcrun simctl io $UDID recordVideo $DISP --codec=h264 -f $OUT/$1.mp4 >/dev/null 2>&1 & echo $! }
stoprec() { kill -INT $1; sleep 3 }
# 1. text field, fast
mode text; p=$(rec text-recording)
$T/typeruns.sh $OUT/text 30 5 $FX $FY $CX $CY; CHARS=a-z $T/typeruns.sh $OUT/text-2ms 15 2 $FX $FY $CX $CY
stoprec $p
# 2. secure field, fast
mode secure; p=$(rec secure-recording)
$T/typeruns.sh $OUT/secure 30 5 $FX $FY $CX $CY; $T/typeruns.sh $OUT/secure-2ms 15 2 $FX $FY $CX $CY
stoprec $p
# 3. worklet filter, mask and maxLength at normal speed
p=$(rec worklets-recording)
mode filter; $T/cases.sh $OUT/filter 1a2b3 1a2b3 60 $FX $FY $CX $CY
mode filter; $T/cases.sh $OUT/filter 9x8y7z6w 9x8y7z6w 60 $FX $FY $CX $CY
mode mask; $T/cases.sh $OUT/mask 55512345678 55512345678 60 $FX $FY $CX $CY
mode max; $T/cases.sh $OUT/max abcdefghijklmno abcdefghijklmno 60 $FX $FY $CX $CY
mode max; $T/cases.sh $OUT/max a1b2c3d4e5f6g7h8 a1b2c3d4e5f6g7h8 60 $FX $FY $CX $CY
stoprec $p
# 4. worklet filter, fast (information)
mode filter; p=$(rec filter-fast-recording)
CHARS=a-z0-9 $T/typeruns.sh $OUT/filter-5ms 10 5 $FX $FY $CX $CY
stoprec $p
log "batch end"
