#!/system/bin/sh
(
  until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
  cur=$(settings get global hidden_api_blacklist_exemptions)
  new=$(echo "$cur" | tr ',' '\n' | grep -v 'Landroid/media/audiofx/AudioEffect;->[sg]etParameter(\[B\[B)I' | paste -sd, -)
  if [ -z "$new" ] || [ "$new" = null ]; then settings delete global hidden_api_blacklist_exemptions; else settings put global hidden_api_blacklist_exemptions "$new"; fi
) &
