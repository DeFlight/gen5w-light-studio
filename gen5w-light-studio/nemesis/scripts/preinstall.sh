#!/system/bin/sh
# NEMESIS preinstall (full root, cwd the staged package): one Light Studio per car. With
# HMG-API's Light Studio mod installed, two engines would fight over the light.
if [ -d "${ROOT:-}/data/hmgapi/mods/gen5w-light-studio" ]; then
    echo "Light Studio is already installed through HMG-API: remove it there first"
    exit 1
fi
[ -f payload/engine.jar ] && [ -f payload/LightStudio.apk ] || { echo "not a complete Light Studio package"; exit 1; }
exit 0
