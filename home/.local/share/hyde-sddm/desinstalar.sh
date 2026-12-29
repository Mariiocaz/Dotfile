#!/usr/bin/env bash
# Vuelve al inicio de sesion original. Uso: sudo ~/.local/share/hyde-sddm/desinstalar.sh
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Run it with sudo."; exit 1; }
rm -f /etc/sddm.conf.d/10-hyde.conf
rm -rf /usr/share/sddm/themes/hyde-minimal
COPIA="$(cd "$(dirname "$0")" && pwd)/teclado-original"
if [ -d "$COPIA" ]; then
    [ -f "$COPIA/vconsole.conf" ] && cp "$COPIA/vconsole.conf" /etc/vconsole.conf
    [ -f "$COPIA/00-keyboard.conf" ] && cp "$COPIA/00-keyboard.conf" /etc/X11/xorg.conf.d/00-keyboard.conf
    rm -rf "${COPIA:?}"
fi
echo "Original login screen and keyboard restored. Reboot to apply."
