<p align="center">
  <img src="README/computer.png" alt="Linux Classic" width="128"/>
</p>

<h1 align="center">Linux Classic</h1>

<p align="center">
  A Windows-95-style desktop theme for Xfce 4.16.<br>
  GTK 2 / GTK 3 / xfwm4, Tux icons, X11 cursors and pixel bitmap fonts.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPLv3-blue.svg" alt="License: GPL v3"/></a>
  <a href="https://xfce.org/"><img src="https://img.shields.io/badge/Xfce-4.16-2284F2.svg" alt="Xfce 4.16"/></a>
  <a href="https://www.gtk.org/"><img src="https://img.shields.io/badge/GTK-2%20%2B%203-7FE729.svg" alt="GTK 2 and 3"/></a>
  <a href="https://www.x.org/"><img src="https://img.shields.io/badge/X11-cursors-FF7F2A.svg" alt="X11 cursors"/></a>
  <a href="https://github.com/ikhlasulov/linux-classic/releases"><img src="https://img.shields.io/github/v/release/ikhlasulov/linux-classic?label=release" alt="Latest release"/></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.ru.md">Русский</a>
</p>

## Overview

**Linux Classic** is a free total-conversion theme that dresses Xfce 4.16 as a
classic workstation: beveled GTK 2 and GTK 3 widgets, square window-manager
decorations, a solid teal desktop, Cronyx pixel fonts and the classic 95
cursor set. One name — `Linux-Classic` — selects the GTK theme, the window
manager theme, the icon theme and the cursor theme.

Everything installs into your home directory. The only system-wide change
happens on distributions whose fontconfig blocks bitmap fonts (Debian, for
example): the installer disables the blocking rule so the Cronyx fonts render.

## Screenshots

<p align="center">
  <a href="README/first.png"><img src="README/first.png" alt="Linux Classic desktop with Mousepad, Thunar and the Whisker menu" width="49%"/></a>
  <a href="README/second.png"><img src="README/second.png" alt="Linux Classic desktop context menu and cascading applications menu" width="49%"/></a>
</p>

## Features

- **GTK 2 and GTK 3 themes** — beveled 3-D buttons, menus, tabs, scrollbars and
  entries, with matching notification styling.
- **xfwm4 decorations** — Windows-95-style title bars and pixel-precise
  buttons, plus a Metacity theme for Flashback and MATE.
- **Icon theme** — Chicago95-based and Tux-flavoured: 16–256 px bitmaps and
  scalable SVGs, with the Whisker Menu start button built in.
- **X11 cursors** — the classic 95 cursor set, shipped under the same
  `Linux-Classic` name as the icons.
- **Pixel bitmap fonts** — Cronyx Cyrillic (Helvetica, Courier and Times
  analogues) plus Less and More Perfect DOS VGA.
- **Panel profile** — Whisker Menu, classic tasklist, system tray and a clock.
- **Background** — the solid teal desktop colour of the era (`#008080`); no
  image file is needed.
- **System sounds** — the Windows 95 sound scheme from Chicago95: the startup
  chime, the dialog dings, the recycle-bin sound and the classic login/logout
  sounds, installed as the `Linux-Classic` sound theme.
- **Terminal profile** — Xfce Terminal with the system pixel font, a block
  cursor, no blinking or bell, tabs on top and an 80×24 default window.
- **Installer** — one `./install.sh` installs everything and tunes Xfce:
  fonts, icon sizes, compositing, notifications, sounds, terminal settings,
  Thunar views and the desktop background.

## Installation

### Installer (recommended)

```bash
tar -xJf linux-classic.tar.xz
cd linux-classic
./install.sh
```

The installer copies the theme into your home directory, loads the panel
profile and applies the Xfce settings via `xfconf-query`. If fontconfig blocks
bitmap fonts, it disables the blocking rule with `sudo`, asking for the
password only when needed.

The sound theme is installed to `~/.local/share/sounds/Linux-Classic` and
enabled in Xfce 4.16 through XSETTINGS and GTK's `settings.ini`. Xfce has no
built-in login sound, so the installer also adds
`~/.config/autostart/linux-classic-startup.desktop`, which plays the classic
startup chime. Remove that file if you prefer a silent login.

The installer also merges `Terminal/terminalrc` into
`~/.config/xfce4/terminal/terminalrc`. Keys the theme does not set, such as a
custom terminal colour scheme, are preserved.

After the installer finishes, **log out of the Xfce session and log back in**.
Some applications and desktop components keep the old theme, fonts and cursors
until they are restarted; a fresh session applies everything consistently.

### Manual

```bash
cp -a Theme/Linux-Classic  ~/.themes/
cp -a Icons/Linux-Classic  ~/.icons/
cp -a Sounds/Linux-Classic ~/.local/share/sounds/
cp -a Fonts/.              ~/.local/share/fonts/
fc-cache -f
```

Then pick `Linux-Classic` in Appearance (style and icons), Window Manager and
Mouse (cursor theme), and set the fonts to `Helvetica 8` / `Courier 10.5`.
Set the desktop background to a solid colour, `#008080`.

For the sound theme, enable both event-sound options in Appearance → Settings
and select the theme with:

```bash
xfconf-query -c xsettings -p /Net/SoundThemeName -s Linux-Classic
xfconf-query -c xsettings -p /Net/EnableEventSounds -s true
xfconf-query -c xsettings -p /Net/EnableInputFeedbackSounds -s true
```

GTK also needs `gtk-sound-theme-name=Linux-Classic` and
`gtk-modules=canberra-gtk-module` in `~/.config/gtk-3.0/settings.ini`.

The `*.disabled` files are Chicago95's silent placeholders. Rename one to
`.wav` to enable that event; for example, `button-pressed.disabled` becomes
`button-pressed.wav`.

For the terminal, copy `Terminal/terminalrc` to
`~/.config/xfce4/terminal/terminalrc` (or merge only the keys you want) and
restart Xfce Terminal:

```bash
mkdir -p ~/.config/xfce4/terminal
cp Terminal/terminalrc ~/.config/xfce4/terminal/terminalrc
```

### Bitmap fonts on Debian and friends

Some distributions ship a fontconfig rule that rejects bitmap fonts — and the
Cronyx fonts are bitmaps. The installer handles this automatically; manually:

```bash
sudo mv /etc/fonts/conf.d/70-no-bitmaps.conf /etc/fonts/conf.d/70-no-bitmaps.conf.bak
```

If your system ships `70-no-bitmaps-except-emoji.conf` instead, rename that
file the same way.

## Updating

Download the new release and run `./install.sh` again; or replace the
directories listed above and run `fc-cache -f`. The sound theme, the startup
entry and the terminal profile are refreshed as well. Then log out of Xfce
and log back in, just as after a fresh installation.

## Project structure

```text
Theme/Linux-Classic   GTK 2, GTK 3, xfwm4, Metacity and notify themes
Icons/Linux-Classic   icon theme with the cursor set — one name for both
Sounds/Linux-Classic  classic Windows 95 sound theme (WAV)
Terminal/terminalrc   Xfce Terminal appearance and behaviour
Fonts/cronyx          Cronyx Cyrillic bitmap fonts (OTB)
Fonts/vga             Less/More Perfect DOS VGA fonts (TTF)
Panel/                xfce4-panel-profiles backup of the panel layout
README/first.png      desktop with Mousepad, Thunar and the Whisker menu
README/second.png     desktop and applications context menus
install.sh            installer
README/computer.png   the mascot of this README
```

## Credits

Linux Classic is a rework of **Chicago95** by grassmunk: the GTK themes,
window-manager decorations, icon set, cursor set and panel artwork are derived
from [Chicago95](https://github.com/grassmunk/Chicago95), which is itself based
on Xfce-Redmond by dbbolton.

> Linux Classic is an independent project. It is not affiliated with, endorsed
> by, or supported by the authors of Chicago95.

Third-party components:

- **Theme, icons, cursors, panel assets and system sounds**: derived from
  [Chicago95](https://github.com/grassmunk/Chicago95) by grassmunk
  (GPL-3.0+/MIT), based on Xfce-Redmond by dbbolton. The sound files are the
  classic Windows 95 scheme distributed with Chicago95.
- **Cronyx Cyrillic fonts**: the classic X11 KOI8-R bitmap font set,
  converted to the OTB format.
- **DOS VGA fonts**: Less Perfect DOS VGA and More Perfect DOS VGA by VileR
  ([int10h.org](https://int10h.org/oldschool-pc-fonts/)).

## License

Copyright (C) 2026 Ikhlasulov.

Linux Classic is free software: you can redistribute it and/or modify it under
the terms of the **GNU General Public License, version 3 or later**. See
[LICENSE](LICENSE) for the full text. Third-party components are described
in [CREDITS](CREDITS).

## Author

**Ikhlasulov** — [github.com/ikhlasulov](https://github.com/ikhlasulov)

Contributions, bug reports and screenshots are welcome.
