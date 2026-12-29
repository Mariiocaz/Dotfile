#!/usr/bin/env bash
# Devuelve la configuracion que habia antes de instalar.
set -euo pipefail
RAIZ="$HOME/.dotfile-backups"

ayuda() {
    cat <<'FIN'
Uso: ./restore.sh [--list | --first | CARPETA]

Sin opciones vuelve al ultimo respaldo que hizo install.sh.

  --list     Muestra los respaldos
  --first    Vuelve al mas antiguo: como estaba todo antes de la primera instalacion
  CARPETA    Vuelve a ese respaldo

La configuracion actual no se borra: queda en ~/.dotfile-backups/antes-de-restaurar-*
No desinstala paquetes.
FIN
}

lista() { find "$RAIZ" -mindepth 1 -maxdepth 1 -type d -name '20*' 2>/dev/null | sort; }
case "${1:-}" in
    -h|--help) ayuda; exit 0 ;;
    --list) lista; exit 0 ;;
    --first) COPIA="$(lista | head -n1)" ;;
    "") COPIA="$(lista | tail -n1)" ;;
    *) COPIA="$1" ;;
esac
[ -n "$COPIA" ] && [ -d "$COPIA/files" ] && [ -f "$COPIA/nuevos.txt" ] || { echo "No encuentro un respaldo valido." >&2; exit 1; }
COPIA="$(readlink -f "$COPIA")"

read -rp "Volver a $COPIA? [s/N] " r
[[ "$r" =~ ^[sSyY]$ ]] || { echo "Cancelado, no se cambio nada."; exit 0; }

ACTUAL="$RAIZ/antes-de-restaurar-$(date +%Y%m%d-%H%M%S)"
apartar() {  # mueve lo actual a $ACTUAL
    mkdir -p "$(dirname "$ACTUAL/$1")"
    mv "$2" "$ACTUAL/$1"
}

# Lo que no existia antes de instalar
while IFS= read -r item; do
    if [ "$item" = .local/share/hyde-sddm ] && [ -f /etc/sddm.conf.d/10-hyde.conf ]; then continue; fi
    if [ -e "$HOME/$item" ] || [ -L "$HOME/$item" ]; then apartar "$item" "$HOME/$item"; fi
done < "$COPIA/nuevos.txt"

# Lo que si existia
AQUI="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
while IFS= read -r item; do
    [ -e "$COPIA/files/$item" ] || continue
    destino="$HOME/$item"
    if [ -L "$destino" ] && [ -e "$destino" ]; then destino="$(readlink -f "$destino")"; fi
    if [ -e "$destino" ] || [ -L "$destino" ]; then apartar "$item" "$destino"; fi
    mkdir -p "$(dirname "$destino")"
    cp -a "$COPIA/files/$item" "$destino"
done < <(grep -vE '^\s*(#|$)' "$AQUI/items.txt"; echo .config/mimeapps.list)

echo "Listo. Lo que tenias recien quedo en $ACTUAL"
if [ -f /etc/sddm.conf.d/10-hyde.conf ]; then
    echo "La pantalla de inicio de sesion sigue instalada. Para quitarla:"
    echo "  sudo ~/.local/share/hyde-sddm/desinstalar.sh"
fi
echo "Cierra la sesion y vuelve a entrar."
