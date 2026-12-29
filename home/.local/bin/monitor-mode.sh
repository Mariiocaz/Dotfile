#!/usr/bin/env bash
INTERNAL=$(hyprctl monitors all -j | jq -r ".[] | select(.name | startswith(\"eDP\")) | .name" | head -n1)
EXTERNAL=$(hyprctl monitors all -j | jq -r ".[] | select(.name | startswith(\"eDP\") | not) | .name" | head -n1)
INTERNAL=${INTERNAL:-eDP-1}
if [ -z "$EXTERNAL" ]; then notify-send "Monitors" "No external monitor connected"; exit 1; fi
OPTIONS="Internal screen only\nExternal monitor only\nExtend\nDuplicate (Mirror)"
if command -v rofi >/dev/null 2>&1; then
    CHOICE=$(echo -e "$OPTIONS" | rofi -dmenu -p "Display ($EXTERNAL)")
elif command -v wofi >/dev/null 2>&1; then
    CHOICE=$(echo -e "$OPTIONS" | wofi --dmenu --prompt "Display ($EXTERNAL)")
else
    CHOICE=$(echo -e "$OPTIONS" | fuzzel -d -p "Display ($EXTERNAL): ")
fi
# Aplica un cambio y lo recuerda durante esta sesion, para que una recarga de
# Hyprland (por ejemplo al cambiar el wallpaper) no lo deshaga. Lo lee custom.lua.
STATE="$XDG_RUNTIME_DIR/monitor-mode-$HYPRLAND_INSTANCE_SIGNATURE.lua"
aplicar() { hyprctl eval "$1"; echo "$1" >> "$STATE"; }
[ -n "$CHOICE" ] && echo "-- externo: $EXTERNAL" > "$STATE"

case "$CHOICE" in
    "Internal screen only")
        aplicar "hl.monitor({ output = \"$INTERNAL\", disabled = false, mode = \"preferred\", position = \"0x0\", scale = 1 })"
        aplicar "hl.monitor({ output = \"$EXTERNAL\", disabled = true })"
        ;;
    "External monitor only")
        aplicar "hl.monitor({ output = \"$EXTERNAL\", disabled = false, mode = \"preferred\", position = \"0x0\", scale = 1 })"
        aplicar "hl.monitor({ output = \"$INTERNAL\", disabled = true })"
        ;;
    "Extend")
        aplicar "hl.monitor({ output = \"$INTERNAL\", disabled = false, mode = \"preferred\", position = \"0x0\", scale = 1 })"
        aplicar "hl.monitor({ output = \"$EXTERNAL\", disabled = false, mode = \"preferred\", position = \"auto\", scale = 1 })"
        ;;
    "Duplicate (Mirror)")
        aplicar "hl.monitor({ output = \"$INTERNAL\", disabled = false, mode = \"preferred\", position = \"0x0\", scale = 1 })"
        aplicar "hl.monitor({ output = \"$EXTERNAL\", disabled = false, mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"$INTERNAL\" })"
        ;;
esac
