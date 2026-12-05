#!/system/bin/sh
# NEMESIS preuninstall (full root). NEMESIS runs it for an uninstall and before an update
# (the new package already staged). Both: stop the engine, which puts the car's own light
# back. An uninstall also removes the app and Light Studio's files.
umask 077
D=${ROOT:-}/data/nemesis/lightstudio
STAGE=${ROOT:-}/data/local/tmp/nemesis/stage/deflight.lightstudio
if [ -f $D/engine.pid ]; then
    kill "$(cat $D/engine.pid)" 2>/dev/null
    i=0; while [ -f $D/engine.pid ] && [ $i -lt 20 ]; do sleep 1; i=$((i + 1)); done
fi
# not running, or it didn't finish: put the car's light back here
if [ -f $D/saved.txt ] && [ -f $D/engine.jar ]; then
    LS_DATA=$D CLASSPATH=$D/engine.jar app_process /system/bin com.deflight.lightstudio.engine.Engine restore
fi
caller=$(cat /proc/$PPID/cmdline 2>/dev/null)
case $caller in
    *uninstall*) ;;
    *) if grep -q '^id=deflight.lightstudio$' "$STAGE/NEMESIS.data" 2>/dev/null; then
           echo "update: settings kept"; exit 0
       fi ;;
esac
pm uninstall com.deflight.lightstudio >/dev/null 2>&1
rm -rf $D
echo "Light Studio removed; the car's own light settings are back"
exit 0
