#!/system/bin/sh
# Light Studio's lamp engine (Java, app_process, as root). When HMG-API stops it (the mod
# turned off or removed), the trap puts the car's own light settings back first.
J=$HMGAPI_MOD_DIR/engine.jar
restore() {
    echo "stopping: putting the car's own light back"
    CLASSPATH=$J app_process /system/bin com.deflight.lightstudio.engine.Engine restore
    exit 0
}
trap restore TERM INT HUP
# the NEMESIS-only Light Studio is on this unit: it drives the light, this one stays idle
if [ -f /data/nemesis/lightstudio/engine.jar ] || [ -f /data/lightstudio/engine.jar ]; then
    echo "the NEMESIS-only Light Studio is installed: this copy does nothing (remove one of them)"
    while :; do sleep 3600; done
fi
CLASSPATH=$J app_process /system/bin com.deflight.lightstudio.engine.Engine run &
wait $!
echo "engine exited ($?)"
