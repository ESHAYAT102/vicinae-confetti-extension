# Vicinae Confetti

Raycast-style confetti for Linux. A Vicinae command that fires confetti across **every screen** at once.

- Pops from both bottom corners, in the style of Raycast's Confetti.
- A transparent click-through overlay (layer-shell), so it never takes focus or blocks the mouse.
- Run it again while it is playing and it fires another burst instead of stacking windows.

## Requirements

- Hyprland, Sway or any other Wayland compositor that supports layer-shell
- [Vicinae](https://github.com/vicinaehq/vicinae)
- Python 3 with GTK 3, cairo and the layer-shell bindings
  (Arch: `python-gobject python-cairo gtk3 gtk-layer-shell`; the installer fetches them with pacman)

## Install

```bash
curl -fsSL https://gitlab.eshayat.com/eshayat/vicinae-confetti-extension/-/raw/main/install.sh | bash
```

Or from a checkout:

```bash
git clone https://gitlab.eshayat.com/eshayat/vicinae-confetti-extension.git
cd vicinae-confetti-extension
./install.sh
```

The script checks the dependencies, then copies `package.json`, `confetti.js`, `confetti.py` and `assets/icon.png` into
`~/.local/share/vicinae/extensions/confetti` (or `$XDG_DATA_HOME/vicinae/extensions/confetti`). There is nothing to build.
Run it again any time to update.

Then open Vicinae and run **Confetti**. If the command is not listed, restart Vicinae.

## Uninstall

```bash
./install.sh --uninstall
```

## Bind it to a key

The command can also be run from a shell, which makes it easy to bind in your compositor:

```bash
~/.local/share/vicinae/extensions/confetti/confetti.py
```

Hyprland example: `bind = SUPER ALT, SPACE, exec, ~/.local/share/vicinae/extensions/confetti/confetti.py`

## How it works

| File | What it does |
|---|---|
| `package.json` | The Vicinae extension manifest: one no-view command, "Confetti". |
| `confetti.js` | The command. It pokes the running overlay through a FIFO in `$XDG_RUNTIME_DIR` (`vicinae-confetti-<uid>`) to fire another burst, or starts `confetti.py` if none is running. |
| `confetti.py` | The overlay: one transparent GTK3 layer-shell window per monitor with a cairo particle animation. It stays running in the background and listens on the FIFO for the next burst. |
| `assets/icon.png` | The command icon. |

## License

MIT
