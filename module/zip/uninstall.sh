#!/system/bin/sh
# Runs once when the module is removed: undo what service.sh did.
while read -r n; do [ -e "$n" ] && echo 0 > "$n"; done < /data/adb/iplay70_stock.nodes 2>/dev/null
# Crash recovery: back to the GSI's state, where this property is not set.
if command -v resetprop > /dev/null 2>&1; then resetprop -p --delete persist.vendor.ssr.restart_level
elif [ -x /data/adb/ksu/bin/resetprop ]; then /data/adb/ksu/bin/resetprop -p --delete persist.vendor.ssr.restart_level
else setprop persist.vendor.ssr.restart_level ALL_DISABLE; fi
(
  until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
  sleep 5
  cmd package install-existing --user 0 com.android.phone > /dev/null 2>&1
) &
rm -f /data/adb/iplay70_stock.nodes /data/adb/iplay70_stock.log
