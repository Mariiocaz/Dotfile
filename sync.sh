#!/usr/bin/env bash
# Copia la configuracion actual de este equipo al repositorio.
# Despues revisa con `git diff` y haz tu commit.
set -euo pipefail
REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$REPO"

EXCLUIR=(
    --exclude='*.bak' --exclude='*.tmp' --exclude='.git'
    --exclude='fish_variables'          # estado de fish, con rutas del usuario
    --exclude='/bookmarks'              # tus carpetas marcadas en las ventanas de archivos
    --exclude='hyprlock-ml4w.conf'
    --exclude='/wallpapers/'            # se copian aparte, segun wallpapers.txt
    --exclude='/teclado-original/'      # copia de seguridad de cada equipo
    --exclude='/tema/datos/*'           # se genera al instalar
    --exclude='/overview/assets/image.png'
)

leer() { grep -vE '^\s*(#|$)' "$1"; }

while IFS= read -r item; do
    origen="$HOME/$item"; destino="home/$item"
    if [ ! -e "$origen" ]; then echo "falta, se omite: ~/$item"; continue; fi
    mkdir -p "$(dirname "$destino")"
    if [ -d "$origen" ]; then
        mkdir -p "$destino"
        rsync -a --delete --delete-excluded "${EXCLUIR[@]}" "$(readlink -f "$origen")/" "$destino/"
    else
        cp -pL "$origen" "$destino"
    fi
done < <(leer items.txt)

# Wallpapers elegidos
mkdir -p home/.config/ml4w/wallpapers
while IFS= read -r w; do
    cp -p "$HOME/.config/ml4w/wallpapers/$w" home/.config/ml4w/wallpapers/ || echo "falta el wallpaper: $w"
done < <(leer wallpapers.txt)

# El tema de iconos hereda del Kora instalado, sin enlaces al de este equipo
find home/.local/share/icons/kora-minimal -type l -lname "*kora/*" -delete
rm -f home/.local/share/icons/kora-minimal/icon-theme.cache
mkdir -p home/.local/share/hyde-sddm/tema/datos
touch home/.local/share/hyde-sddm/tema/datos/.gitkeep

# Nada de rutas personales en el repositorio
grep -rlIF "$HOME" home | while IFS= read -r f; do sed -i "s#$HOME#@HOME@#g" "$f"; done || true

if grep -rnIE 'BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}' home; then
    echo "ATENCION: lo de arriba parece una clave. Revisalo antes de subir nada." >&2
    exit 1
fi
echo "Repositorio actualizado. Revisa con: git status && git diff"
