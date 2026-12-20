#!/system/bin/sh
# The stock DTS app calls AudioEffect.setParameter/getParameter, hidden APIs on Android 16.
until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
API='Landroid/media/audiofx/AudioEffect;->setParameter([B[B)I,Landroid/media/audiofx/AudioEffect;->getParameter([B[B)I'
cur=$(settings get global hidden_api_blacklist_exemptions)
case "$cur" in *"AudioEffect;->setParameter"*) ;; null|"") settings put global hidden_api_blacklist_exemptions "$API" ;; *) settings put global hidden_api_blacklist_exemptions "$cur,$API" ;; esac
