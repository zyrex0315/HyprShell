-- ================================ --
-- x-shell/rules.lua
-- ================================ --

-- Quickshell Layer Rules (x-shell animates its own surfaces, so compositor
-- layer animations stay off to avoid double-animation stutter; translucent
-- panels/overlays get compositor blur).
hl.layer_rule({
    name = "x-shell-noanim",
    match = { namespace = "^x-shell(-.*)?$" },
    no_anim = true,
})

hl.layer_rule({
    name = "x-shell-blur",
    match = { namespace = "^x-shell-(shell|deck|clipboard|summon)$" },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0.15,
})

-- Companion Window Rules
hl.window_rule({
    name = "x-shell-satty",
    match = { class = "^(com\\.gabm\\.satty)$" },
    float = true,
    center = true,
    pin = true,
})

hl.window_rule({
    name = "x-shell-popups",
    match = { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol|nm-connection-editor|blueman-manager|xdg-desktop-portal-gtk|org\\.gnome\\.Polkit)$" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "x-shell-pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin = true,
})

