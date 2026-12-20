# Sourced by Magisk during install.
if [ "$(getprop ro.product.vendor.device)" != "iPlay_70_mini_Ultra" ]; then
  abort "! Only for the Alldocube iPlay 70 mini Ultra (U880)."
fi
[ "$ARCH" = arm64 ] || abort "! arm64 only"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
ui_print "- Reboot to apply. Log: /data/adb/iplay70_stock.log"
