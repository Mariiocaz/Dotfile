#!/usr/bin/env bash
# Instalador del entorno. Uso: ./install.sh --help
set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
PAQUETES=true; APPS=false; SDDM=false; SI=false; PRUEBA=false

ayuda() {
    cat <<'FIN'
Uso: ./install.sh [opciones]

Sin opciones instala los paquetes del escritorio y copia la configuracion.
Antes guarda lo que ya tengas en ~/.dotfile-backups (se deshace con ./restore.sh).

  --sddm          Instala tambien la pantalla de inicio de sesion (usa sudo)
  --apps          Instala tambien las apps personales (packages/apps.txt y flatpak.txt)
  --no-packages   Solo copia la configuracion, sin instalar paquetes
  --dry-run       Muestra lo que haria, sin cambiar nada
  -y, --yes       No pide confirmacion al empezar
  -h, --help      Muestra esta ayuda
FIN
}

while [ $# -gt 0 ]; do
    case "$1" in
        --sddm) SDDM=true ;;
        --apps) APPS=true ;;
        --no-packages) PAQUETES=false ;;
        --dry-run) PRUEBA=true ;;
        -y|--yes) SI=true ;;
        -h|--help) ayuda; exit 0 ;;
        *) echo "Opcion desconocida: $1" >&2; ayuda >&2; exit 1 ;;
    esac
    shift
done

paso()  { printf '\n\033[1;33m==>\033[0m %s\n' "$1"; }
aviso() { printf '\033[1;31m  !\033[0m %s\n' "$1" >&2; }
error() { aviso "$1"; exit 1; }
leer()  { grep -vE '^\s*(#|$)' "$1"; }
hacer() { if $PRUEBA; then printf '  [prueba] %s\n' "$*"; else "$@"; fi; }

[ "$(id -u)" != 0 ] || error "Ejecutalo con tu usuario, sin sudo. El script pide la clave cuando la necesita."
if $PAQUETES; then
    command -v pacman >/dev/null || error "Este instalador es para Arch, CachyOS y derivados (no encuentro pacman)."
else
    $PRUEBA || command -v rsync >/dev/null || error "Falta rsync: sudo pacman -S rsync"
    ! $APPS || error "--apps y --no-packages no se pueden usar juntos."
fi

echo "Repositorio:   $REPO"
echo "Paquetes:      $PAQUETES   Apps: $APPS   Inicio de sesion: $SDDM"
if ! $SI && ! $PRUEBA; then
    read -rp "Continuar? [s/N] " r
    [[ "$r" =~ ^[sSyY]$ ]] || { echo "Cancelado, no se cambio nada."; exit 0; }
fi

# --- Paquetes -----------------------------------------------------------------
aur_helper() { command -v yay || command -v paru || true; }

instalar_yay() {
    hacer sudo pacman -S --needed --noconfirm base-devel git
    if $PRUEBA; then echo "  [prueba] compilar yay-bin desde el AUR"; return; fi
    local tmp; tmp="$(mktemp -d)"
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
    rm -rf "${tmp:?}"
}

if $PAQUETES; then
    paso "Paquetes del escritorio (actualiza el sistema a la vez)"
    mapfile -t lista < <(leer "$REPO/packages/desktop.txt")
    hacer sudo pacman -Syu --needed "${lista[@]}"

    paso "Paquetes del AUR"
    [ -n "$(aur_helper)" ] || instalar_yay
    AUR="$(aur_helper)"; AUR="${AUR:-yay}"
    mapfile -t lista < <(leer "$REPO/packages/aur.txt")
    hacer "$AUR" -S --needed "${lista[@]}"

    if $APPS; then
        paso "Apps personales"
        mapfile -t lista < <(leer "$REPO/packages/apps.txt")
        hacer "$AUR" -S --needed "${lista[@]}" || aviso "Alguna app no se instalo; el resto sigue."
        mapfile -t lista < <(leer "$REPO/packages/flatpak.txt")
        hacer flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        hacer flatpak install --user -y flathub "${lista[@]}" || aviso "Alguna app de Flatpak no se instalo."
    fi
fi

# --- Respaldo -----------------------------------------------------------------
COPIA="$HOME/.dotfile-backups/$(date +%Y%m%d-%H%M%S)"
paso "Respaldo de lo que ya tienes en $COPIA"
hacer mkdir -p "$COPIA/files"
$PRUEBA || : > "$COPIA/nuevos.txt"
while IFS= read -r item; do
    if [ -e "$HOME/$item" ]; then
        hacer mkdir -p "$(dirname "$COPIA/files/$item")"
        hacer cp -a "$(readlink -f "$HOME/$item")" "$COPIA/files/$item"
    elif ! $PRUEBA; then
        echo "$item" >> "$COPIA/nuevos.txt"   # no existia: restore.sh lo quita
    fi
done < <(leer "$REPO/items.txt"; echo .config/mimeapps.list)

# --- Configuracion ------------------------------------------------------------
paso "Configuracion"
while IFS= read -r item; do
    origen="$REPO/home/$item"
    [ -e "$origen" ] || { aviso "no esta en el repositorio: $item"; continue; }
    destino="$HOME/$item"
    # Si es un enlace (asi lo deja ML4W) se escribe en el archivo real
    if [ -L "$destino" ]; then
        if [ -e "$destino" ]; then destino="$(readlink -f "$destino")"; else hacer rm "$destino"; fi
    fi
    hacer mkdir -p "$(dirname "$destino")"
    if [ -d "$origen" ]; then
        hacer mkdir -p "$destino"
        hacer rsync -a "$origen/" "$destino/"
    else
        hacer cp -p "$origen" "$destino"
    fi
done < <(leer "$REPO/items.txt")

if ! $PRUEBA; then
    # Rutas con el nombre de usuario
    while IFS= read -r f; do
        sed -i "s#@HOME@#$HOME#g" "$HOME/${f#"$REPO"/home/}"
    done < <(grep -rlIF '@HOME@' "$REPO/home" || true)

    # Carpetas donde matugen y los scripts escriben
    mkdir -p "$HOME/.mydotfiles" "$HOME/.cache/wal" "$HOME/.config/walker" \
             "$HOME/.cache/ml4w/hyprland-dotfiles" "$HOME/Pictures"

    # Un hyprland.conf viejo no debe competir con hyprland.lua
    if [ -f "$HOME/.config/hypr/hyprland.conf" ]; then
        mv "$HOME/.config/hypr/hyprland.conf" "$HOME/.config/hypr/hyprland.conf.anterior"
        aviso "Tu hyprland.conf quedo como hyprland.conf.anterior"
    fi

    # fish espera oh-my-posh en ~/.local/bin
    if [ ! -e "$HOME/.local/bin/oh-my-posh" ] && [ -x /usr/bin/oh-my-posh ]; then
        ln -sfn /usr/bin/oh-my-posh "$HOME/.local/bin/oh-my-posh"
        echo ".local/bin/oh-my-posh" >> "$COPIA/nuevos.txt"
    fi

    # Las carpetas se abren en Nautilus (si no, puede ganar kitty), salvo que ya hayas elegido otra app
    if command -v xdg-mime >/dev/null && [ -f /usr/share/applications/org.gnome.Nautilus.desktop ] \
        && ! grep -qs '^inode/directory=' "$HOME/.config/mimeapps.list"; then
        xdg-mime default org.gnome.Nautilus.desktop inode/directory || true
    fi

    # Iconos: solo se incluyen las carpetas grises, el resto sale de Kora
    kora=""
    for d in "$HOME/.local/share/icons/kora" /usr/share/icons/kora; do
        if [ -d "$d" ]; then kora="$d"; break; fi
    done
    if [ -n "$kora" ]; then
        iconos="$HOME/.local/share/icons/kora-minimal"
        for d in actions animations apps categories devices emblems emotes mimetypes panel status places/symbolic; do
            if [ -d "$kora/$d" ]; then ln -sfn "$kora/$d" "$iconos/$d"; fi
        done
    else
        aviso "No encuentro los iconos Kora (paquete kora-icon-theme); algunas apps saldran sin icono."
    fi

    # Primer wallpaper; los colores se generan solos al entrar a Hyprland
    cache="$HOME/.cache/ml4w/hyprland-dotfiles"
    wall="$HOME/.config/ml4w/wallpapers/1405995.png"
    [ -s "$cache/current_wallpaper" ] || echo "$wall" > "$cache/current_wallpaper"
    if [ ! -f "$cache/blurred_wallpaper.png" ] && command -v magick >/dev/null; then
        magick "$wall" -resize 75% -blur 50x30 "$cache/blurred_wallpaper.png"
    fi
    if command -v magick >/dev/null && command -v jq >/dev/null; then
        "$HOME/.config/ml4w/scripts/hyde-avatar" >/dev/null || true
        "$HOME/.config/ml4w/scripts/hyde-lock" images || aviso "La pantalla de bloqueo saldra sin fondo hasta que cambies el wallpaper."
    fi
fi

# --- Inicio de sesion ---------------------------------------------------------
if $SDDM; then
    paso "Pantalla de inicio de sesion (SDDM)"
    tema="$HOME/.local/share/hyde-sddm"
    hacer sudo "$tema/instalar.sh"
    if [ ! -e /etc/systemd/system/display-manager.service ]; then
        hacer sudo systemctl enable sddm.service
    elif ! readlink /etc/systemd/system/display-manager.service | grep -q sddm; then
        aviso "Usas otro gestor de inicio de sesion. Para cambiar a SDDM: sudo systemctl enable --force sddm"
    fi
fi

if $PRUEBA; then
    paso "Fin de la prueba: no se cambio nada."
else
    paso "Listo. Cierra la sesion y entra a Hyprland."
    echo "Para deshacer: $REPO/restore.sh"
fi
