#!/system/bin/sh
# Magisk boot script backup for Mic Anchor.
# Install to /data/adb/service.d/micanchor.sh and chmod 755.
#
#   adb push micanchor.sh /sdcard/Download/
#   adb shell su -c 'cp /sdcard/Download/micanchor.sh /data/adb/service.d/ && chmod 755 /data/adb/service.d/micanchor.sh'
#
# Redundant with BootReceiver, but this device's kiosk launcher has been
# unreliable about delivering BOOT_COMPLETED. Starting twice is harmless --
# the service ignores a duplicate start.

PKG="com.micanchor"
SVC="$PKG/.MicAnchorService"
LOG="/data/local/tmp/micanchor-boot.log"

# Wait for the framework to finish coming up.
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 2
done

# Give the audio HAL and ActivityManager a brief moment to settle without
# waiting so long that a hotword/assistant service wins the mic race.
sleep 5

echo "$(date): starting $SVC" >> "$LOG"

ATTEMPTS=0
while [ "$ATTEMPTS" -lt 5 ]; do
    if am start-foreground-service -n "$SVC" >> "$LOG" 2>&1 \
        || am startservice -n "$SVC" >> "$LOG" 2>&1; then
        break
    fi
    ATTEMPTS=$((ATTEMPTS + 1))
    sleep 2
done

exit 0
