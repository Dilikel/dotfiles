# 🐧 Dotfiles

🇬🇧 [English version](README.EN.md)

Мои конфиги для **Arch Linux** (Wayland) на базе **[niri](https://github.com/YaLTeR/niri)** и **[labwc](https://github.com/labwc/labwc)**: разделение по железу и установщик на Python. Симлинки раскладываются через [GNU Stow](https://www.gnu.org/software/stow/).

| Компонент                  | Что используется                                                                                                                        |
| -------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| Композитор                 | [niri](https://github.com/YaLTeR/niri) / [labwc](https://github.com/labwc/labwc)                                                        |
| Сессия                     | [uwsm](https://github.com/Vladimir-csp/uwsm)                                                                                            |
| Панель / уведомления / OSD | [waybar](https://github.com/Alexays/Waybar), [mako](https://github.com/emersion/mako), [swayosd](https://github.com/ErikReider/SwayOSD) |
| Лаунчер                    | [rofi](https://github.com/davatorium/rofi)                                                                                              |
| Терминал / шелл            | [foot](https://codeberg.org/dnkl/foot), [fish](https://github.com/fish-shell/fish-shell)                                                |
| Редактор                   | [neovim](https://github.com/neovim/neovim) (на базе [LazyVim](https://github.com/LazyVim/LazyVim))                                      |
| Файловый менеджер          | [yazi](https://github.com/sxyazi/yazi) (в терминале), [nautilus](https://github.com/GNOME/nautilus)                                     |
| Сеть                       | [iwd](https://git.kernel.org/pub/scm/network/wireless/iwd.git/) + [systemd-networkd](https://github.com/systemd/systemd) + [systemd-resolved](https://github.com/systemd/systemd) |
| Раскладка клавиатуры       | [keyd](https://github.com/rvaiya/keyd) (CapsLock: Esc по тапу, слой навигации по зажатию)                                               |

---

## 🗂 Структура репозитория

```
dotfiles/
├── install.py            # установщик
├── base/                 # общие конфиги (fish, nvim, foot, rofi, yazi, mako, waybar-стили, ~/.local/bin ...)
├── system/               # системные файлы, раскладываются в /  (например /etc/keyd/default.conf)
├── niri/                 # конфиги композитора niri
├── labwc/                # конфиги стекового композитора labwc
└── install/
    ├── packages/         # списки пакетов (pacman / yay) для базовой системы, niri, labwc и драйверов
    └── conf/etc/systemd/network/   # шаблоны .network для systemd-networkd
```

Внутри `niri/` и `labwc/` конфиги разложены по **профилям** (каждый профиль это отдельный stow-пакет):

| Профиль          | Назначение                                                               |
| ---------------- | ------------------------------------------------------------------------ |
| `base`           | общие настройки композитора: бинды, визуал, автозапуск, правила окон     |
| `pc` / `laptop`  | мониторы (`monitors.kdl` для [niri](https://github.com/YaLTeR/niri), `kanshi` для [labwc](https://github.com/labwc/labwc)) и ввод под машину |
| `amd` / `nvidia` | переменные окружения и настройки под видеокарту                          |

Пример: `niri/base`, `niri/laptop`, `niri/nvidia` или `labwc/base`, `labwc/pc`, `labwc/nvidia`.

---

## ⚡ Быстрый старт

### 0. Свежая установка Arch

Обновляем систему и ставим то, что нужно для запуска установщика:

```bash
sudo pacman -Syu
sudo pacman -S git python
```

### 1. Клонирование

```bash
git clone https://github.com/Dilikel/dotfiles
cd dotfiles
```

### 2. Автоматическая установка

```bash
python install.py
```

Что делает установщик по шагам:

1. Копирует шаблоны `install/conf/etc/systemd/network/*.network` в `/etc/systemd/network/`, включает [`iwd`](https://git.kernel.org/pub/scm/network/wireless/iwd.git/), [`systemd-networkd`](https://github.com/systemd/systemd), [`systemd-resolved`](https://github.com/systemd/systemd), делает `/etc/resolv.conf` ссылкой на `stub-resolv.conf` (чтобы DNS шёл через [`systemd-resolved`](https://github.com/systemd/systemd)) и включает `multilib` в `pacman.conf`.
2. Ставит базовые пакеты из `install/packages/pacman`.
3. Обновляет зеркала через [`rate-mirrors`](https://github.com/westandskif/rate-mirrors) (подбирает самые быстрые для RU и перезаписывает `/etc/pacman.d/mirrorlist`; если что-то пошло не так, старый список остаётся).
4. Собирает и ставит [`yay`](https://github.com/Jguer/yay), затем пакеты из `install/packages/yay`.
5. Спрашивает, какие **драйверы видеокарты** ставить (`amd`, `nvidia`, оба или пропустить) и ставит пакеты из `install/packages/drivers/<имя>`.
6. Включает сервисы [`keyd`](https://github.com/rvaiya/keyd), [`cups`](https://github.com/OpenPrinting/cups) и `bluetooth` (см. [Сервисы](#-сервисы)).
7. Раскладывает `base` в `~` и `system` в `/` через stow.
8. Спрашивает, какие композиторы ([`niri`](https://github.com/YaLTeR/niri), [`labwc`](https://github.com/labwc/labwc)) ставить, устанавливает их пакеты и раскладывает `<композитор>/base`.
9. Спрашивает, какие профили подключить (например `pc nvidia` или `laptop amd`) и раскладывает их.

Установщик можно безопасно запускать повторно: уже установленные пакеты, [`yay`](https://github.com/Jguer/yay), включённые сервисы, `multilib` и симлинки он пропускает или пересоздаёт (`stow -R`). Если на месте будущего симлинка лежит обычный файл, stow сообщит о конфликте, и его нужно убрать или перенести вручную.

### 3. Установка отдельных пакетов

Все пакеты перечислены списками в `install/packages/` (один пакет на строку, `#` для комментариев), так что можно поставить что-то выборочно:

```bash
sudo pacman -S <пакет>         # пакет из официальных репозиториев
yay -S <пакет>                 # пакет из AUR (yay нельзя запускать через sudo)
```

Или поставить целый список разом:

```bash
sudo pacman -S --needed - < install/packages/pacman
```

### 4. Ручная установка (через stow)

Если не хочется запускать установщик, всё делается руками. Пример для **[niri](https://github.com/YaLTeR/niri) на ПК с NVIDIA** (для AMD вместо `nvidia` пиши `amd`, для ноутбука вместо `pc` пиши `laptop`):

```bash
# общие конфиги и системные файлы
stow -v -t ~ base
sudo stow -v -t / system

# конфиги niri (или cd labwc для labwc)
cd niri
stow -v -t ~ base pc nvidia
```

Перед ручной установкой [`labwc`](https://github.com/labwc/labwc) также стоит заранее создать общие директории, чтобы stow раскладывал файлы по отдельности:

```bash
mkdir -p ~/.config/{foot,hypr,waybar,uwsm/env.d,uwsm/env-labwc.d,labwc/environment.d}
cd labwc
stow -v -t ~ base pc nvidia
```

Сеть при ручной установке настраивается так:

```bash
sudo cp install/conf/etc/systemd/network/*.network /etc/systemd/network/
sudo systemctl enable --now iwd systemd-networkd systemd-resolved
sudo ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
```

### 5. Запуск

Подключи `~/.local/bin` в `PATH` для [`fish`](https://github.com/fish-shell/fish-shell) и сделай скрипты исполняемыми:

```fish
fish_add_path ~/.local/bin
chmod +x ~/.local/bin/*
```

Запуск [`niri`](https://github.com/YaLTeR/niri) или [`labwc`](https://github.com/labwc/labwc) делается через [`uwsm`](https://github.com/Vladimir-csp/uwsm) (например, из TTY: `uwsm start niri.desktop` или `uwsm start labwc.desktop`).

---

## 🔌 Сервисы

Установщик включает эти сервисы сам. Если ставил вручную, включи их командой `sudo systemctl enable --now <сервис>`:

| Сервис                                                                                                  | Зачем                                                  |
| ------------------------------------------------------------------------------------------------------- | ------------------------------------------------------ |
| [`iwd`](https://git.kernel.org/pub/scm/network/wireless/iwd.git/)                                       | Wi-Fi, с ним работает [`impala`](https://github.com/pythops/impala) |
| [`systemd-networkd`](https://github.com/systemd/systemd), [`systemd-resolved`](https://github.com/systemd/systemd) | сеть и DNS                                             |
| [`keyd`](https://github.com/rvaiya/keyd)                                                                | переназначение клавиш (CapsLock и слой навигации)      |
| [`cups`](https://github.com/OpenPrinting/cups)                                                          | сервер печати: без него не работают принтеры и сканеры |
| `bluetooth`                                                                                             | демон [`bluez`](https://github.com/bluez/bluez), с ним работает [`bluetui`](https://github.com/pythops/bluetui) |

[`impala`](https://github.com/pythops/impala) и [`bluetui`](https://github.com/pythops/bluetui) это только TUI-клиенты: сами они в фоне не запускаются, но общаются с сервисами [`iwd`](https://git.kernel.org/pub/scm/network/wireless/iwd.git/) и `bluetooth`, и без них ничего не покажут.

Слой навигации [`keyd`](https://github.com/rvaiya/keyd): `CapsLock + h/j/k/l` это стрелки, `w/b` это прыжки по словам (`Shift` выделяет), `a/e` это Home/End, `u/d` это PageUp/PageDown, `x` это Delete.

---

## 🔧 Управление симлинками

Все команды выполняются из корня репозитория (или из папки `niri/` для её профилей).

| Задача                                | Команда                    |
| ------------------------------------- | -------------------------- |
| Создать ссылки                        | `stow -v -t ~ <пакет>`     |
| Удалить ссылки                        | `stow -D -t ~ <пакет>`     |
| Обновить ссылки (добавил новые файлы) | `stow -R -t ~ <пакет>`     |
| Системные файлы (в `/`)               | `sudo stow -v -t / system` |

**Удалить все конфиги:**

```bash
stow -D -t ~ base
sudo stow -D -t / system
cd niri
stow -D -t ~ base pc nvidia
```

**Переключить GPU (например, с NVIDIA на AMD):**

```bash
cd niri
stow -D -t ~ nvidia
stow -v -t ~ amd
```

**Добавить новый конфиг:** положи файл в нужный пакет с сохранением пути относительно `~` (например `base/.config/foo/foo.conf`) и выполни `stow -R -t ~ base`.

> Файлы `*.md`, `*.sh` и `*.png` исключены из stow через `.stow-local-ignore`.

---

## 🛠 Удобные команды

**Перезагрузка конфигов:**

```bash
makoctl reload                      # уведомления
labwc --reconfigure                 # перезагрузка конфига labwc (или Mod + Shift + R)
sudo systemctl restart keyd         # keyd (после правки /etc/keyd/default.conf)
```

[niri](https://github.com/YaLTeR/niri) подхватывает изменения своего конфига сам, перезапускать его не нужно.

**Система и пакеты:**

```bash
sudo pacman -Syu                    # обновить систему
yay -Syu                            # обновить систему + AUR
sudo pacman -Rns <пакет>            # удалить пакет вместе с зависимостями
pacman -Qdtq | sudo pacman -Rns -   # удалить пакеты-сироты
```

**Обновить зеркала** (установщик делает это сам, команда нужна для ручного обновления):

```bash
rate-mirrors --protocol https --entry-country RU --concurrency 20 arch | sudo tee /etc/pacman.d/mirrorlist
sudo pacman -Sy
```

**Быстрые клавиши:**

| Бинд              | Что открывается                                                                              |
| ----------------- | -------------------------------------------------------------------------------------------- |
| `Mod + Shift + W` | [`impala`](https://github.com/pythops/impala), Wi-Fi                                         |
| `Mod + Shift + B` | [`bluetui`](https://github.com/pythops/bluetui), Bluetooth                                   |
| `Mod + Shift + A` | [`wiremix`](https://github.com/tsowell/wiremix), звук                                        |
| `Mod + Shift + T` | [`btop`](https://github.com/aristocratos/btop), мониторинг                                   |
| `Mod + Shift + P` | переключение профиля питания                                                                 |
| `Mod + Shift + E` | переключение тачпада                                                                         |
| `Mod + Shift + S` | блокировка экрана ([`hyprlock`](https://github.com/hyprwm/hyprlock))                         |
| `Mod + Shift + V` | история буфера обмена ([`cliphist`](https://github.com/sentriz/cliphist) + [`rofi`](https://github.com/davatorium/rofi)) |

**Полезное:**

```bash
systemctl --user status <сервис>    # статус пользовательского сервиса
journalctl -b -p err                # ошибки текущей загрузки
powerprofilesctl get                # текущий профиль питания
```
