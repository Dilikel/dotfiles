# 🐧 Dotfiles

🇷🇺 [Русская версия](README.md)

My configs for **Arch Linux** (Wayland) built around **[niri](https://github.com/YaLTeR/niri)** and **[labwc](https://github.com/labwc/labwc)**: per-hardware profiles and a Python installer. Symlinks are managed with [GNU Stow](https://www.gnu.org/software/stow/).

| Component                 | Used                                                                                                                                    |
| ------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| Compositor                | [niri](https://github.com/YaLTeR/niri) / [labwc](https://github.com/labwc/labwc)                                                        |
| Session                   | [uwsm](https://github.com/Vladimir-csp/uwsm)                                                                                            |
| Bar / notifications / OSD | [waybar](https://github.com/Alexays/Waybar), [mako](https://github.com/emersion/mako), [swayosd](https://github.com/ErikReider/SwayOSD) |
| Launcher                  | [rofi](https://github.com/davatorium/rofi)                                                                                              |
| Terminal / shell          | [foot](https://codeberg.org/dnkl/foot), [fish](https://github.com/fish-shell/fish-shell)                                                |
| Editor                    | [neovim](https://github.com/neovim/neovim) ([LazyVim](https://github.com/LazyVim/LazyVim) based)                                        |
| File manager              | [yazi](https://github.com/sxyazi/yazi) (terminal), [nautilus](https://github.com/GNOME/nautilus)                                         |
| Networking                | [iwd](https://git.kernel.org/pub/scm/network/wireless/iwd.git/) + [systemd-networkd](https://github.com/systemd/systemd) + [systemd-resolved](https://github.com/systemd/systemd) |
| Keyboard layout           | [keyd](https://github.com/rvaiya/keyd) (CapsLock: Esc on tap, navigation layer on hold)                                                 |

---

## 🗂 Repository layout

```
dotfiles/
├── install.py            # installer
├── base/                 # shared configs (fish, nvim, foot, rofi, yazi, mako, waybar styles, ~/.local/bin ...)
├── system/               # system files, stowed into /  (e.g. /etc/keyd/default.conf)
├── niri/                 # niri compositor configs
├── labwc/                # labwc stacking compositor configs
└── install/
    ├── packages/         # package lists (pacman / yay) for base system, niri, labwc and drivers
    └── conf/etc/systemd/network/   # .network templates for systemd-networkd
```

Inside `niri/` and `labwc/`, configs are split into **profiles** (each profile is a separate stow package):

| Profile          | Purpose                                                                     |
| ---------------- | --------------------------------------------------------------------------- |
| `base`           | shared compositor settings: binds, visuals, autostart, window rules         |
| `pc` / `laptop`  | monitors (`monitors.kdl` for [niri](https://github.com/YaLTeR/niri), `kanshi` for [labwc](https://github.com/labwc/labwc)) and per-machine input |
| `amd` / `nvidia` | environment variables and settings for the GPU                              |

Example: `niri/base`, `niri/laptop`, `niri/nvidia` or `labwc/base`, `labwc/pc`, `labwc/nvidia`.

---

## ⚡ Quick start

### 0. Fresh Arch install

Update the system and install what the installer needs:

```bash
sudo pacman -Syu
sudo pacman -S git python
```

### 1. Clone

```bash
git clone https://github.com/Dilikel/dotfiles
cd dotfiles
```

### 2. Automatic install

```bash
python install.py
```

What the installer does, step by step:

1. Copies the `install/conf/etc/systemd/network/*.network` templates into `/etc/systemd/network/`, enables [`iwd`](https://git.kernel.org/pub/scm/network/wireless/iwd.git/), [`systemd-networkd`](https://github.com/systemd/systemd), [`systemd-resolved`](https://github.com/systemd/systemd), links `/etc/resolv.conf` to `stub-resolv.conf` (so DNS goes through [`systemd-resolved`](https://github.com/systemd/systemd)) and enables `multilib` in `pacman.conf`.
2. Installs base packages from `install/packages/pacman`.
3. Updates the mirrors with [`rate-mirrors`](https://github.com/westandskif/rate-mirrors) (picks the fastest ones for RU and overwrites `/etc/pacman.d/mirrorlist`; if anything fails, the old list is kept).
4. Builds and installs [`yay`](https://github.com/Jguer/yay), then installs packages from `install/packages/yay`.
5. Asks which **GPU drivers** to install (`amd`, `nvidia`, both, or skip) and installs the packages from `install/packages/drivers/<name>`.
6. Enables the [`keyd`](https://github.com/rvaiya/keyd), [`cups`](https://github.com/OpenPrinting/cups) and `bluetooth` services (see [Services](#-services)).
7. Stows `base` into `~` and `system` into `/`.
8. Asks which compositors ([`niri`](https://github.com/YaLTeR/niri), [`labwc`](https://github.com/labwc/labwc)) to install, installs their packages and stows `<compositor>/base`.
9. Asks which profiles to enable (for example `pc nvidia` or `laptop amd`) and stows them.

The installer is safe to re-run: already installed packages, [`yay`](https://github.com/Jguer/yay), enabled services, `multilib` and symlinks are skipped or recreated (`stow -R`). If a regular file sits where a symlink should go, stow reports a conflict and you need to move or remove that file yourself.

### 3. Installing individual packages

Every package is listed in `install/packages/` (one per line, `#` for comments), so you can pick only what you need:

```bash
sudo pacman -S <package>       # package from the official repositories
yay -S <package>               # package from the AUR (never run yay with sudo)
```

Or install a whole list at once:

```bash
sudo pacman -S --needed - < install/packages/pacman
```

### 4. Manual install (with stow)

If you don't want to run the installer, everything can be done by hand. Example for **[niri](https://github.com/YaLTeR/niri) on a desktop PC with NVIDIA** (use `amd` instead of `nvidia` for AMD, and `laptop` instead of `pc` for a laptop):

```bash
# shared configs and system files
stow -v -t ~ base
sudo stow -v -t / system

# niri configs (or cd labwc for labwc)
cd niri
stow -v -t ~ base pc nvidia
```

Before stowing [`labwc`](https://github.com/labwc/labwc) manually, pre-create shared directories so stow links individual files without conflicts:

```bash
mkdir -p ~/.config/{foot,hypr,waybar,uwsm/env.d,uwsm/env-labwc.d,labwc/environment.d}
cd labwc
stow -v -t ~ base pc nvidia
```

Networking for a manual install is set up like this:

```bash
sudo cp install/conf/etc/systemd/network/*.network /etc/systemd/network/
sudo systemctl enable --now iwd systemd-networkd systemd-resolved
sudo ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
```

### 5. Launch

Add `~/.local/bin` to `PATH` in [`fish`](https://github.com/fish-shell/fish-shell) and make the scripts executable:

```fish
fish_add_path ~/.local/bin
chmod +x ~/.local/bin/*
```

Start [`niri`](https://github.com/YaLTeR/niri) or [`labwc`](https://github.com/labwc/labwc) through [`uwsm`](https://github.com/Vladimir-csp/uwsm) (for example from a TTY: `uwsm start niri.desktop` or `uwsm start labwc.desktop`).

---

## 🔌 Services

The installer enables these services itself. If you installed manually, enable them with `sudo systemctl enable --now <service>`:

| Service                                                                                                            | What for                                                                                                     |
| ------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------ |
| [`iwd`](https://git.kernel.org/pub/scm/network/wireless/iwd.git/)                                                  | Wi-Fi, used by [`impala`](https://github.com/pythops/impala)                                                 |
| [`systemd-networkd`](https://github.com/systemd/systemd), [`systemd-resolved`](https://github.com/systemd/systemd) | networking and DNS                                                                                           |
| [`keyd`](https://github.com/rvaiya/keyd)                                                                           | key remapping (CapsLock and the navigation layer)                                                            |
| [`cups`](https://github.com/OpenPrinting/cups)                                                                     | print server: printers and scanners need it                                                                  |
| `bluetooth`                                                                                                        | the [`bluez`](https://github.com/bluez/bluez) daemon, used by [`bluetui`](https://github.com/pythops/bluetui) |

[`impala`](https://github.com/pythops/impala) and [`bluetui`](https://github.com/pythops/bluetui) are only TUI clients: they don't run in the background, but they talk to the [`iwd`](https://git.kernel.org/pub/scm/network/wireless/iwd.git/) and `bluetooth` services and show nothing without them.

[`keyd`](https://github.com/rvaiya/keyd) navigation layer: `CapsLock + h/j/k/l` are arrows, `w/b` jump by words (`Shift` selects), `a/e` are Home/End, `u/d` are PageUp/PageDown, `x` is Delete.

---

## 🔧 Managing symlinks

Run all commands from the repo root (or from `niri/` for its profiles).

| Task                                   | Command                    |
| -------------------------------------- | -------------------------- |
| Create links                           | `stow -v -t ~ <package>`   |
| Remove links                           | `stow -D -t ~ <package>`   |
| Refresh links (after adding new files) | `stow -R -t ~ <package>`   |
| System files (into `/`)                | `sudo stow -v -t / system` |

**Remove all configs:**

```bash
stow -D -t ~ base
sudo stow -D -t / system
cd niri
stow -D -t ~ base pc nvidia
```

**Switch GPU (for example from NVIDIA to AMD):**

```bash
cd niri
stow -D -t ~ nvidia
stow -v -t ~ amd
```

**Add a new config:** put the file into the right package keeping its path relative to `~` (for example `base/.config/foo/foo.conf`) and run `stow -R -t ~ base`.

> `*.md`, `*.sh` and `*.png` files are excluded from stow via `.stow-local-ignore`.

---

## 🛠 Handy commands

**Reloading configs:**

```bash
makoctl reload                      # notifications
labwc --reconfigure                 # reload labwc config (or Mod + Shift + R)
sudo systemctl restart keyd         # keyd (after editing /etc/keyd/default.conf)
```

[niri](https://github.com/YaLTeR/niri) picks up changes to its own config automatically, no restart needed.

**System and packages:**

```bash
sudo pacman -Syu                    # update the system
yay -Syu                            # update the system + AUR
sudo pacman -Rns <package>          # remove a package with its dependencies
pacman -Qdtq | sudo pacman -Rns -   # remove orphaned packages
```

**Update mirrors** (the installer does this itself, the command is for manual updates):

```bash
rate-mirrors --protocol https --entry-country RU --concurrency 20 arch | sudo tee /etc/pacman.d/mirrorlist
sudo pacman -Sy
```

**Shortcuts:**

| Bind              | Opens                                                                                                                    |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `Mod + Shift + W` | [`impala`](https://github.com/pythops/impala), Wi-Fi                                                                     |
| `Mod + Shift + B` | [`bluetui`](https://github.com/pythops/bluetui), Bluetooth                                                               |
| `Mod + Shift + A` | [`wiremix`](https://github.com/tsowell/wiremix), audio                                                                   |
| `Mod + Shift + T` | [`btop`](https://github.com/aristocratos/btop), monitoring                                                               |
| `Mod + Shift + P` | toggle power profile                                                                                                     |
| `Mod + Shift + E` | toggle touchpad                                                                                                          |
| `Mod + Shift + S` | lock screen ([`hyprlock`](https://github.com/hyprwm/hyprlock))                                                           |
| `Mod + Shift + V` | clipboard history ([`cliphist`](https://github.com/sentriz/cliphist) + [`rofi`](https://github.com/davatorium/rofi))     |

**Misc:**

```bash
systemctl --user status <service>   # status of a user service
journalctl -b -p err                # errors from the current boot
powerprofilesctl get                # current power profile
```
