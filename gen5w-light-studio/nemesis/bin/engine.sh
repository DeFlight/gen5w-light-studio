#!/system/bin/sh
# Light Studio's lamp engine for the NEMESIS-only package ([service.0], mode=background):
# NEMESIS starts it at boot and after an install. It runs engine.jar as root, reading the
# app's own settings file. Stopped (TERM), it puts the car's own light settings back first.
# Output goes to NEMESIS's service log (/data/nemesis/logs/deflight.lightstudio/engine.log,
# Manager > Logs). Light Studio's own files are in /data/nemesis/lightstudio.
umask 077
D=/data/nemesis/lightstudio
J=$D/engine.jar
mkdir -p $D
export LS_DATA=$D
export LS_SETTINGS=/data/data/com.deflight.lightstudio/files/settings.json
# one engine at a time
if [ -f $D/engine.pid ] && kill -0 "$(cat $D/engine.pid)" 2>/dev/null; then
    echo "already running"; exit 0
fi
echo $$ > $D/engine.pid
restore() {
    echo "stopping: putting the car's own light back"
    [ -n "$E" ] && kill "$E" 2>/dev/null
    CLASSPATH=$J app_process /system/bin com.deflight.lightstudio.engine.Engine restore 2>&1
    rm -f $D/engine.pid
    exit 0
}
trap restore TERM INT HUP
# NEMESIS doesn't restart a background service: an engine that stops on an error is started
# again here after 10 s (the engine itself waits for the car's services first)
while :; do
    CLASSPATH=$J app_process /system/bin com.deflight.lightstudio.engine.Engine run 2>&1 &
    E=$!
    wait $E
    echo "engine exited ($?): starting it again in 10 s"
    E=
    sleep 10
done
