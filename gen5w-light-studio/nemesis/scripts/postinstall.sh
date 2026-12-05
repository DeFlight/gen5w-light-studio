#!/system/bin/sh
# NEMESIS postinstall (full root, cwd the installed package): the engine into
# /data/nemesis/lightstudio and the app, install and update alike. NEMESIS then starts the
# engine service ([service.0]).
umask 077
D=${ROOT:-}/data/nemesis/lightstudio
mkdir -p $D || { echo "couldn't create $D"; exit 1; }
# 1.0.8 and earlier used /data/lightstudio: keep its saved car settings, then remove it
OLD=${ROOT:-}/data/lightstudio
if [ -d $OLD ]; then
    [ -f $OLD/saved.txt ] && [ ! -f $D/saved.txt ] && cp -f $OLD/saved.txt $D/saved.txt
    rm -rf $OLD
fi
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
