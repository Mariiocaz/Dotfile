-- Estilo HyDE sobre ML4W.
-- Para desactivarlo: borra o renombra este archivo y ejecuta `hyprctl reload`.
-- Colores: salen de colors.lua, que matugen regenera con cada wallpaper.

-- Cambia la transparencia de un color "rgba(rrggbbaa)": "00" invisible, "ff" solido
local function con_alfa(color, alfa)
    return (color:gsub("%x%x%)$", alfa .. ")"))
end

-- PASO 1: ventanas -----------------------------------------------------------
hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 8,
        border_size = 2,
        col = {
            -- Neutro y tenue: grises del wallpaper (matugen) con transparencia
            active_border   = con_alfa(outline, "b3"),
            inactive_border = con_alfa(outline_variant, "80"),
            -- Color de acento liso: comenta las dos de arriba y descomenta estas
            -- active_border   = primary,
            -- inactive_border = surface_container_high,
            -- Degradado del wallpaper: comenta las activas y descomenta estas
            -- active_border   = { colors = { primary, tertiary }, angle = 45 },
            -- inactive_border = { colors = { outline_variant, surface_container_high }, angle = 45 },
            -- Catppuccin Mocha fijo: comenta las activas y descomenta estas
            -- active_border   = { colors = { "rgba(cba6f7ff)", "rgba(f5c2e7ff)" }, angle = 45 },
            -- inactive_border = { colors = { "rgba(45475aff)", "rgba(313244ff)" }, angle = 45 },
        },
    },
    decoration = {
        rounding = 10,
        shadow = { enabled = false },
        blur = {
            enabled        = true,
            size           = 6,
            passes         = 3,
            ignore_opacity = true,
            xray           = false,
        },
    },
})

-- Animaciones: el preset "dynamic" de ML4W usa las mismas curvas que HyDE
load_variant("animations-dynamic.lua", "animations")
-- El degradado del borde gira una vez al enfocar, no en bucle (gasta menos GPU)
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner", style = "once" })

-- PASO 4: transparencias suaves (activa / inactiva), como HyDE pero mas discretas.
-- "override" hace que el valor sea exacto y no se multiplique con el de ML4W.
hl.window_rule({
    name = "hyde-opacity-apps",
    match = { class = "^(code|code-oss|Code|org.gnome.Nautilus|org.gnome.TextEditor)$" },
    opacity = "0.94 override 0.90 override",
})
-- Kitty ya tiene su propio fondo transparente: que el texto quede siempre nitido
hl.window_rule({
    name = "hyde-opacity-kitty",
    match = { class = "^(kitty|dotfiles-floating)$" },
    opacity = "1.0 override 0.95 override",
})
-- Navegador, video y documentos siempre opacos
hl.window_rule({
    name = "hyde-opaco",
    match = { class = "^(firefox|mpv|vlc|org.gnome.Evince|org.pwmt.zathura|ONLYOFFICE)$" },
    opacity = "1.0 override 1.0 override",
})

-- Ventana de bienvenida (antes se llamaba "ML4W Welcome")
hl.window_rule({
    name = "hyde-welcome",
    match = { title = "^Welcome$", class = "^org.quickshell$" },
    float = true,
    center = true,
    pin = true,
    size = "700 600"
})

-- Ventana de ajustes (antes se llamaba "ML4W Dotfiles Settings")
hl.window_rule({
    name = "hyde-settings",
    match = { title = "^Dotfiles Settings$", class = "^org.quickshell$" },
    float = true,
    center = true,
    pin = true,
    size = "900 600"
})

-- PANTALLAS: respeta lo elegido con SUPER + P al recargar ------------------------
-- Solo dura la sesion actual y solo si el monitor externo sigue conectado.
local function externo_conectado(nombre)
    for i = 0, 3 do
        local f = io.open("/sys/class/drm/card" .. i .. "-" .. nombre .. "/status", "r")
        if f then
            local estado = f:read("*l")
            f:close()
            if estado == "connected" then return true end
        end
    end
    return false
end

local modo = (os.getenv("XDG_RUNTIME_DIR") or "") .. "/monitor-mode-"
    .. (os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or "") .. ".lua"
local f = io.open(modo, "r")
if f then
    local externo = (f:read("*l") or ""):match("^%-%- externo: (.+)$")
    f:close()
    if externo and externo_conectado(externo) then dofile(modo) end
end
