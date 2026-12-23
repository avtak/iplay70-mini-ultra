#!/system/bin/sh
# Runs after every boot (Magisk late_start service).
MODDIR=${0%/*}
LOG=/data/adb/iplay70_stock.log
: > "$LOG"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; }
log "start $(grep '^version=' "$MODDIR/module.prop" | cut -d= -f2)"

until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
sleep 5

# Wi-Fi crash: stock /system/etc/init/hw/init.rc sets this property at every boot; a GSI brings its own
# init.rc, so it is lost and a crash of the Wi-Fi firmware restarts the whole tablet. With it, only the
# crashed part restarts. It does not stop the crash itself, which also happens on stock.
# Method from texhno04's tweak module v1.16; confirmed by an owner with the crash (XDA 4754469, #210).
[ "$(getprop persist.vendor.ssr.restart_level)" = ALL_ENABLE ] || setprop persist.vendor.ssr.restart_level ALL_ENABLE
for r in /sys/class/remoteproc/remoteproc*/recovery; do [ -w "$r" ] && echo enabled > "$r"; done
log "ssr: $(for r in /sys/class/remoteproc/remoteproc*; do printf '%s=%s ' "$(cat "$r/name")" "$(cat "$r/recovery")"; done)"

# Double-tap to wake: stock vendor init makes these nodes writable; stock framework wrote them.
NODES=""
for n in /sys/devices/platform/soc/ac0000.qcom,qupv3_0_geni_se/a90000.i2c/i2c-5/5-0062/gesture_function \
         /sys/devices/platform/soc/soc:qcom,dsi-display-primary/panel_gesture_function; do
  [ -e "$n" ] && NODES="$NODES $n"
done
[ -z "$NODES" ] && NODES=$(find /sys/devices/platform/soc -maxdepth 7 \( -name gesture_function -o -name panel_gesture_function \) 2>/dev/null)
echo $NODES | tr ' ' '\n' > /data/adb/iplay70_stock.nodes
log "dt2w nodes:$NODES"
[ "$(settings get secure double_tap_to_wake)" = null ] && settings put secure double_tap_to_wake 1

phone_on() { pm list packages --user 0 2>/dev/null | grep -qx package:com.android.phone; }

# First 5 minutes, every 15 s: keep com.android.phone off for user 0 (on a GSI it spins at
# 150 % CPU looking for a modem; stock has no telephony).
i=0
while [ $i -lt 20 ]; do
  if phone_on; then log "phone: $(pm uninstall --user 0 com.android.phone 2>&1)"; fi
  i=$((i+1)); sleep 15
done &

# Follow Settings > Display > Tap to wake.
last=""
while true; do
  want=$(settings get secure double_tap_to_wake 2>/dev/null); [ "$want" = 1 ] || want=0
  if [ "$want" != "$last" ]; then
    for n in $NODES; do echo "$want" > "$n"; done
    log "dt2w: $want"; last=$want
  fi
  sleep 3
done
