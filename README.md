# Dotfile

Mi escritorio Hyprland para Arch y CachyOS: gris casi puro, con un acento cálido que sale del wallpaper. Está hecho sobre [ML4W](https://github.com/mylinuxforwork/dotfiles), con un estilo inspirado en [HyDE](https://github.com/HyDE-Project/HyDE).

Al cambiar el wallpaper cambian también los colores de la barra, el lanzador, los paneles, las notificaciones, la terminal, los bordes y la pantalla de inicio de sesión.

![Escritorio con la barra, una terminal y el wallpaper](assets/escritorio.png)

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

## Personalizar

Abre los ajustes con `Super` + `I`, o busca "Settings" en el lanzador. En la página **Personalize** puedes cambiar, sin editar archivos:

- Tu foto y tu nombre, que aparecen en el lanzador, en la pantalla de bloqueo y en el inicio de sesión. Sin foto se muestra tu inicial.
- El wallpaper, y con él todos los colores.
- El modo claro u oscuro.
- El estilo de la barra.
- El borde, los espacios y el redondeo de las ventanas. *Reset* vuelve a los valores originales.

Las animaciones se eligen en la página **Appearance**.

La foto y el nombre quedan solo en tu equipo: `sync.sh` no los copia al repositorio.

## Ajustes según tu equipo

| Qué | Dónde |
| --- | --- |
| Pantallas y escala (viene en 1.25) | `~/.config/hypr/monitors.lua`, o la app `nwg-displays` |
| Teclado (viene en EE. UU. internacional) | `~/.config/hypr/input.lua` |
| Variables para NVIDIA | En `~/.config/hypr/conf/environment.lua`, cambia `default.lua` por `nvidia.lua` |
| Programas que se abren al entrar | `~/.config/hypr/conf/autostart.lua` |
| Transparencias, desenfoque y color de los bordes | `~/.config/hypr/custom.lua` |
| Cuánto color tienen los grises | `TINTE` en `~/.local/bin/matugen` (0 es gris puro) |

Uso fish como shell. Para dejarlo por defecto: `chsh -s /usr/bin/fish`. La configuración de zsh también viene, pero necesita [Oh My Zsh](https://ohmyz.sh) y sus plugins, que no se instalan aquí.

Para que la terminal de VS Code muestre los iconos y el logo, agrega esto a su `settings.json`:

```json
"terminal.integrated.fontFamily": "JetBrainsMono Nerd Font",
"terminal.integrated.enableImages": true
```

## Atajos principales

| Atajo | Acción |
| --- | --- |
| `Super` + `Enter` | Terminal |
| `Super` + `Ctrl` + `Enter` | Lanzador de aplicaciones |
| `Super` + `O` | Buscar y abrir archivos |
| `Super` + `I` | Ajustes |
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

Los wallpapers van en `~/.config/ml4w/wallpapers`. La instalación trae varios y parte con el de la foto.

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

### Subir los cambios de tu equipo al repositorio

Cuando cambies algo del escritorio (atajos, barra, colores, etc.):

```bash
cd ~/Dotfile                               # la carpeta donde clonaste el repositorio
git pull                                   # 1. trae lo último de GitHub
./sync.sh                                  # 2. copia la configuración de este equipo
git status && git diff                     # 3. revisa qué cambió
git add -A                                 # 4. guarda y sube
git commit -m "Describe aquí el cambio"
git push
```

`sync.sh` cambia tu carpeta personal por `@HOME@` y se detiene si encuentra algo que parezca una clave. Aun así, revisa los cambios antes de subirlos, porque el repositorio es público.

Los colores cambian con cada wallpaper, así que es normal ver varios archivos `colors` en la lista.

Hay cosas que `sync.sh` no agrega solo. Anótalas antes de ejecutarlo:

| Para agregar | Escríbelo en |
| --- | --- |
| La configuración de otro programa | `items.txt`, por ejemplo `.config/mpv` |
| Un wallpaper | `wallpapers.txt`, solo el nombre del archivo |
| Un paquete | `packages/desktop.txt`, o `packages/aur.txt` si es del AUR |
| Una app personal | `packages/apps.txt` o `packages/flatpak.txt` |

Si solo editas el README o los scripts, no hace falta `sync.sh`.

### Traer los cambios del repositorio a otro equipo

```bash
cd ~/Dotfile
git pull
./install.sh
```

Si cambió la pantalla de inicio de sesión, agrega `--sddm`. Con `./install.sh --no-packages` se copia solo la configuración, sin actualizar el sistema. En ambos casos se reemplazan los ajustes hechos en ese equipo, después de respaldarlos.

## Qué hay aquí

```
install.sh      Instalador
restore.sh      Vuelve a un respaldo
sync.sh         Copia la configuración del equipo al repositorio
items.txt       Archivos y carpetas que forman el entorno
wallpapers.txt  Wallpapers incluidos
packages/       Listas de paquetes
assets/         Imágenes de este README
home/           La configuración, con la misma estructura que tu carpeta personal
```

## Créditos y licencia

- [ML4W Dotfiles](https://github.com/mylinuxforwork/dotfiles), de Stephan Raabe: la base de todo esto y parte de los wallpapers.
- [HyDE](https://github.com/HyDE-Project/HyDE): inspiración del diseño.
- [quickshell-overview](https://github.com/Shanu-Kumawat/quickshell-overview), a partir de [illogical-impulse](https://github.com/end-4/dots-hyprland): la vista general.
- [Kora](https://github.com/bikass/kora): los iconos. `kora-minimal` es una versión recoloreada.
- [Bibata](https://github.com/ful1e5/Bibata_Cursor): el cursor.

Se publica con licencia [GPL-3.0](LICENSE), la misma de ML4W y Kora.
