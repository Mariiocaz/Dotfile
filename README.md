# Dotfile

Mi escritorio Hyprland para Arch y CachyOS: gris casi puro, con un acento cálido que sale del wallpaper. Está hecho sobre [ML4W](https://github.com/mylinuxforwork/dotfiles), con un estilo inspirado en [HyDE](https://github.com/HyDE-Project/HyDE).

Al cambiar el wallpaper cambian también los colores de la barra, el lanzador, los paneles, las notificaciones, la terminal, los bordes y la pantalla de inicio de sesión.

## Instalación rápida

```bash
sudo pacman -S --needed git
git clone https://github.com/Mariiocaz/Dotfile.git ~/Dotfile
~/Dotfile/install.sh --sddm
```

Después cierra la sesión y entra a Hyprland.

El instalador actualiza el sistema, instala los paquetes, guarda tu configuración actual en `~/.dotfile-backups` y copia la nueva. Para ver los pasos antes, sin cambiar nada, usa `./install.sh --dry-run`.

| Opción | Qué hace |
| --- | --- |
| `--sddm` | Instala la pantalla de inicio de sesión. Usa `sudo` y pone el teclado de EE. UU. internacional |
| `--apps` | Instala también mis apps personales ([apps.txt](packages/apps.txt) y [flatpak.txt](packages/flatpak.txt)) |
| `--no-packages` | Copia solo la configuración |
| `--dry-run` | Muestra lo que haría |
| `-y`, `--yes` | No pide confirmación al empezar |

### Requisitos

- Arch Linux, CachyOS o un derivado, con un usuario que pueda usar `sudo`.
- Hyprland con configuración en Lua. Está probado con la versión 0.57.2.
- Conexión a internet. Si no tienes `yay` ni `paru`, se instala `yay`.

## Ajustes según tu equipo

| Qué | Dónde |
| --- | --- |
| Pantallas y escala (viene en 1.25) | `~/.config/hypr/monitors.lua`, o la app `nwg-displays` |
| Teclado (viene en EE. UU. internacional) | `~/.config/hypr/input.lua` |
| Variables para NVIDIA | En `~/.config/hypr/conf/environment.lua`, cambia `default.lua` por `nvidia.lua` |
| Programas que se abren al entrar | `~/.config/hypr/conf/autostart.lua` |
| Bordes, espacios, transparencias | `~/.config/hypr/custom.lua` |
| Cuánto color tienen los grises | `TINTE` en `~/.local/bin/matugen` (0 es gris puro) |

Uso fish como shell. Para dejarlo por defecto: `chsh -s /usr/bin/fish`. La configuración de zsh también viene, pero necesita [Oh My Zsh](https://ohmyz.sh) y sus plugins, que no se instalan aquí.

## Atajos principales

| Atajo | Acción |
| --- | --- |
| `Super` + `Enter` | Terminal |
| `Super` + `Ctrl` + `Enter` | Lanzador de aplicaciones |
| `Super` + `B` / `E` | Navegador / archivos |
| `Super` + `Q` | Cerrar ventana |
| `Super` + `F` / `T` | Pantalla completa / ventana flotante |
| `Super` + `1`…`9` | Ir a un espacio de trabajo |
| `Super` + `Tab` | Vista general |
| `Super` + `V` | Portapapeles |
| `Super` + `Shift` + `S` | Copiar una zona de la pantalla |
| `Super` + `P` | Elegir pantalla: interna, externa, extender o duplicar |
| `Super` + `Ctrl` + `W` | Elegir wallpaper |
| `Super` + `Shift` + `W` | Wallpaper al azar |
| `Super` + `Ctrl` + `T` | Cambiar el estilo de la barra |
| `Super` + `Ctrl` + `S` | Panel lateral |
| `Super` + `Ctrl` + `L` / `P` | Bloquear / menú de apagado |
| `Super` + `Ctrl` + `K` | Ver todos los atajos |

Los wallpapers van en `~/.config/ml4w/wallpapers`.

## Volver atrás

```bash
./restore.sh          # vuelve al último respaldo
./restore.sh --first  # vuelve a como estaba antes de la primera instalación
./restore.sh --list   # muestra los respaldos
```

La configuración que reemplaza no se borra, queda apartada en `~/.dotfile-backups`. Los paquetes no se desinstalan.

Si instalaste la pantalla de inicio de sesión, se quita aparte:

```bash
sudo ~/.local/share/hyde-sddm/desinstalar.sh
```

## Actualizar

Para traer los cambios del repositorio a un equipo:

```bash
git pull && ./install.sh
```

Esto reemplaza los ajustes que hayas hecho en ese equipo, después de respaldarlos.

Para guardar en el repositorio los cambios hechos en el equipo:

```bash
./sync.sh
git diff
git add -A && git commit -m "Actualiza configuración" && git push
```

`sync.sh` cambia tu carpeta personal por `@HOME@` y se detiene si encuentra algo que parezca una clave. Revisa igual el `git diff` antes de subirlo.

## Qué hay aquí

```
install.sh      Instalador
restore.sh      Vuelve a un respaldo
sync.sh         Copia la configuración del equipo al repositorio
items.txt       Archivos y carpetas que forman el entorno
wallpapers.txt  Wallpapers incluidos
packages/       Listas de paquetes
home/           La configuración, con la misma estructura que tu carpeta personal
```

## Créditos y licencia

- [ML4W Dotfiles](https://github.com/mylinuxforwork/dotfiles), de Stephan Raabe: la base de todo esto y los wallpapers incluidos.
- [HyDE](https://github.com/HyDE-Project/HyDE): inspiración del diseño.
- [quickshell-overview](https://github.com/Shanu-Kumawat/quickshell-overview), a partir de [illogical-impulse](https://github.com/end-4/dots-hyprland): la vista general.
- [Kora](https://github.com/bikass/kora): los iconos. `kora-minimal` es una versión recoloreada.
- [Bibata](https://github.com/ful1e5/Bibata_Cursor): el cursor.

Se publica con licencia [GPL-3.0](LICENSE), la misma de ML4W y Kora.
