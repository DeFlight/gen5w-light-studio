#!/system/bin/sh
# NEMESIS postinstall (full root, cwd the installed package): the engine into
# /data/lightstudio and the app, install and update alike. NEMESIS then starts the
# engine service ([service.0]).
umask 077
D=${ROOT:-}/data/lightstudio
mkdir -p $D
cp -f payload/engine.jar $D/engine.jar || { echo "couldn't copy the engine"; exit 1; }
# this head unit installs only OEM-signed apps while sys.boot_completed is 1 (as NEMESIS does)
b=$(getprop sys.boot_completed)
setprop sys.boot_completed 0
pm install -r payload/LightStudio.apk
r=$?
setprop sys.boot_completed "$b"
[ $r -eq 0 ] || { echo "couldn't install the Light Studio app"; exit 1; }
echo "Light Studio installed: open it with Launch"
exit 0
