#!/system/bin/sh
# NEMESIS Manager's Launch ([app.0]): opens Light Studio, installing the app first if it's
# missing. No package= in NEMESIS.data on purpose: NEMESIS would uninstall the app on an
# update. Manager shows what this prints as a toast.
P=com.deflight.lightstudio
if ! pm path $P 2>/dev/null | grep -q package:; then
    A=${0%/*}/../payload/LightStudio.apk
    [ -f "$A" ] || { echo "Light Studio's app is missing: install the package again"; exit 1; }
    b=$(getprop sys.boot_completed); setprop sys.boot_completed 0
    pm install -r "$A" >/dev/null 2>&1
    setprop sys.boot_completed "$b"
fi
am start -n $P/.Studio >/dev/null 2>&1 && echo "Light Studio" || { echo "couldn't open Light Studio"; exit 1; }
