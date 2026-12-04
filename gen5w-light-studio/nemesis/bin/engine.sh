#!/system/bin/sh
# Light Studio's lamp engine for the NEMESIS-only package ([service.0], mode=background):
# NEMESIS starts it at boot and after an install. It runs engine.jar as root, reading the
# app's own settings file. Stopped (TERM), it puts the car's own light settings back first.
umask 077
D=/data/lightstudio
J=$D/engine.jar
mkdir -p $D
export LS_DATA=$D
export LS_SETTINGS=/data/data/com.deflight.lightstudio/files/settings.json
LOG=$D/engine.log
# one engine at a time
if [ -f $D/engine.pid ] && kill -0 "$(cat $D/engine.pid)" 2>/dev/null; then
    echo "already running"; exit 0
fi
echo $$ > $D/engine.pid
# each start begins a new log; the one before is kept as engine.log.old
[ -f $LOG ] && mv -f $LOG $LOG.old
restore() {
    echo "stopping: putting the car's own light back" >> $LOG
    [ -n "$E" ] && kill "$E" 2>/dev/null
    CLASSPATH=$J app_process /system/bin com.deflight.lightstudio.engine.Engine restore >> $LOG 2>&1
    rm -f $D/engine.pid
    exit 0
}
trap restore TERM INT HUP
# NEMESIS doesn't restart a background service: an engine that stops on an error is started
# again here after 10 s (the engine itself waits for the car's services first)
while :; do
    CLASSPATH=$J app_process /system/bin com.deflight.lightstudio.engine.Engine run >> $LOG 2>&1 &
    E=$!
    wait $E
    echo "engine exited ($?): starting it again in 10 s" >> $LOG
    E=
    sleep 10
done
