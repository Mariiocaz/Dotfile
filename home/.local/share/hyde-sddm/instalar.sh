#!/usr/bin/env bash
# Instala el tema de inicio de sesion. Uso: sudo ~/.local/share/hyde-sddm/instalar.sh
set -euo pipefail
[ "$(id -u)" = 0 ] && [ -n "${SUDO_USER:-}" ] || { echo "Run it with sudo from your own user."; exit 1; }
ORIGEN="$(cd "$(dirname "$0")" && pwd)/tema"
DESTINO=/usr/share/sddm/themes/hyde-minimal
install -d -m 755 "$DESTINO" /etc/sddm.conf.d
install -m 644 "$ORIGEN/Main.qml" "$ORIGEN/theme.conf" "$ORIGEN/metadata.desktop" "$DESTINO/"
# Solo esta carpeta (imagenes, colores y nombre) queda a nombre del usuario, para que
# el fondo se actualice sin contrasena. El codigo del tema es de root.
install -d -m 755 -o "$SUDO_USER" "$DESTINO/datos"
sudo -u "$SUDO_USER" -H "$(dirname "$ORIGEN")/../../bin/hyde-sddm-sync" "$DESTINO/datos"
ln -sfn datos/colores.conf "$DESTINO/theme.conf.user"
printf '[Theme]\nCurrent=hyde-minimal\n' > /etc/sddm.conf.d/10-hyde.conf
# Teclado de EE. UU. en el inicio de sesion y en las consolas de texto, igual que
# en Hyprland (input.lua). Guarda la configuracion anterior la primera vez.
COPIA="$(dirname "$ORIGEN")/teclado-original"
if [ ! -d "$COPIA" ]; then
    install -d "$COPIA"
    for f in /etc/vconsole.conf /etc/X11/xorg.conf.d/00-keyboard.conf; do
        [ -f "$f" ] && cp -p "$f" "$COPIA/"
    done
fi
localectl --no-convert set-x11-keymap us pc105 altgr-intl lv3:ralt_switch
localectl --no-convert set-keymap us
echo "Done. You will see it the next time you reboot or log out."
