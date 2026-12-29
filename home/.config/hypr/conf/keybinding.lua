local name = "default.lua"
load_variant(name,"keybindings")
hl.unbind("SUPER + SHIFT + S")
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))

hl.unbind("SUPER + P")
hl.bind("SUPER + P", hl.dsp.exec_cmd("~/.local/bin/monitor-mode.sh"))

hl.bind("SUPER + Pause", hl.dsp.exec_cmd("systemctl suspend"))

-- Ventana de ajustes (foto, wallpaper, barra...)
hl.bind("SUPER + I", hl.dsp.exec_cmd("~/.config/ml4w/scripts/hyde-settings"), { description = "Open the settings" })

-- Selector de archivos
hl.bind("SUPER + O", hl.dsp.exec_cmd("~/.config/ml4w/scripts/hyde-files"), { description = "Open the file picker" })
