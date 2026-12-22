#!/bin/bash
# Barajas v2.1 (colección propia LÖVE de Smok) para PortMaster.
# Runtime love_11.5 incluido en PortMaster; no se empaqueta el motor.
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then controlfolder="$XDG_DATA_HOME/PortMaster"
else controlfolder="/roms/ports/PortMaster"; fi
source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls
SCRIPTDIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
GAMEDIR=""
for d in "/${directory#/}/ports/barajas" "$SCRIPTDIR/barajas" "$SCRIPTDIR" /userdata/roms/ports/barajas /roms/ports/barajas /storage/roms/ports/barajas; do
  [ -f "$d/gamedata/main.lua" ] && { GAMEDIR="$d"; break; }
  [ -f "$d/barajas/gamedata/main.lua" ] && { GAMEDIR="$d/barajas"; break; }
done
[ -n "$GAMEDIR" ] || { echo "ERROR: barajas/gamedata/main.lua not found"; exit 1; }
CONFDIR="$GAMEDIR/conf"; mkdir -p "$CONFDIR"; cd "$GAMEDIR" || exit 1
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "=== Barajas v2.1 PortMaster (Smok) ==="; echo "GAMEDIR=$GAMEDIR CFW=${CFW_NAME:-?} arch=${DEVICE_ARCH:-?}"
export XDG_DATA_HOME="$CONFDIR" SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
source "$controlfolder/runtimes/love_11.5/love.txt"
$GPTOKEYB "$LOVE_GPTK" &
pm_platform_helper "$LOVE_BINARY"
$LOVE_RUN "$GAMEDIR/gamedata"; CODE=$?
echo "Barajas exited with code $CODE"; pm_finish; exit $CODE
