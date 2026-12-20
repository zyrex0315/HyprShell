https://github.com/user-attachments/assets/f3b4dec1-1cf0-44ee-96f9-4cad47d233e7

# x-shell

A desktop shell for Hyprland, built with [Quickshell](https://quickshell.org).

## Requirements

- Hyprland 0.57+ with a Lua config (`hyprland.lua`)
- quickshell-git
- Fonts: Montserrat, JetBrains Mono, IBM Plex, Material Symbols, Noto Sans CJK
- cliphist, wl-clipboard, wtype, grim, satty, NetworkManager, BlueZ, PipeWire
- Optional: `python-materialyoucolor` and `python-pillow`, so terminals and
  GTK / Qt apps follow the shell's colours
- Optional: [hyprimate](https://github.com/JustinBacher/hyprimate) for the
  window effects — `hyprpm add` it, but don't enable it; the shell loads it
- Optional: `kdeconnect` and `scrcpy` for the phone popout (KDE Connect pairing
  and plugins, clipboard and device actions, plus phone mirroring)

## Install

```sh
git clone https://github.com/shinkuan/x-shell ~/.config/quickshell/x-shell
cd ~/.config/quickshell/x-shell
cp config.example.json config.json
install -Dm755 bin/* -t ~/.local/bin/
ln -s "$PWD/hyprland" ~/.config/hypr/x-shell
ln -s "$PWD/systemd/x-shell.service" ~/.config/systemd/user/
systemctl --user daemon-reload
```

Then in `hyprland.lua`:

```lua
require("x-shell.kgrid")
require("x-shell.hdr")
require("x-shell.rules")
-- your own settings and keybinds here (start from x-shell/keybinds.example.lua)
require("x-shell.gamemode")
require("x-shell.effects")

hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start x-shell.service")
end)
```

## Usage

| Keys | |
|---|---|
| Super | The deck: launcher, quick settings, workspace map |
| Shift + ← → ↓ ↑ in the deck | Dashboard, Settings, Player, Overview |
| Super + Tab | Overview |
| Super + V | Clipboard |
| Super + W | Random wallpaper |
| Super + Shift + W | Wallpaper carousel |
| Super + L | Lock |
| Super + Shift + S | Screenshot |
| Ctrl + Super + arrows | Move around the workspace grid (add Shift to take the window along) |
| Ctrl + Super + Space, Z … E | Switch activity |

In the launcher, `>mode`, `>accent` and `>type` change the look, `=` is a
calculator, `;` searches the clipboard and `:` finds emoji. The wallpaper
carousel previews the previous and next images; use Left/Right, its arrow
buttons, or swipe to choose one. Random selection uses the images beside the
current wallpaper.

The PHONE rail row opens KDE Connect controls (`Super + Alt + P` when using
the example keybinds). Pair the phone with KDE Connect on both devices; the
popout also opens the full KDE Connect app for file sharing, SMS, notifications
and other enabled plugins.
scrcpy mirroring is USB-only to avoid Wi-Fi latency. Connect one phone by USB,
enable USB debugging and accept its authorization prompt. The shell uses a
lower-load 1280-pixel, 60 fps, 4 Mbps video profile.

The NOTE row in the side rail opens a persistent, auto-saved note.

## License

MIT
