#!/bin/sh
# Linux Classic - installer for Xfce 4.16.
# Installs the GTK/xfwm4 theme, the icon+cursors theme, the sound theme,
# the terminal profile, the bitmap fonts and the panel profile, then applies
# the Xfce settings.
set -eu

SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
: "${HOME:?HOME is not set}"

NAME=Linux-Classic
THEME_DIR="$HOME/.themes"
ICON_DIR="$HOME/.icons"
FONT_DIR="$HOME/.local/share/fonts"
SOUND_DIR="$HOME/.local/share/sounds"
TERMINAL_DIR="$HOME/.config/xfce4/terminal"

# Names used by older releases, when icons and cursors were split up.
LEGACY_ICONS="Linux-Classic-tux Linux-Classic_Standard_Cursors"

# xfconf-query only works while a session bus with xfconfd is running, so all
# session settings are guarded by this check instead of failing one by one.
have_session() {
    command -v xfconf-query >/dev/null 2>&1 \
        && xfconf-query -c xsettings -l >/dev/null 2>&1
}

# Set a property, creating it with the right type when it does not exist yet.
prop() { # channel property type value
    if ! xfconf-query -c "$1" -p "$2" -s "$4" 2>/dev/null; then
        xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4"
    fi
}

# GTK 3 reads the sound theme name and the event-sound switches from its
# settings.ini. Xfce 4.16 publishes the switches through XSETTINGS as well,
# but not the theme name, so the file is written directly. Existing keys and
# sections are preserved.
GTK3_INI="$HOME/.config/gtk-3.0/settings.ini"
gtk3_setting() { # key value
    mkdir -p "$(dirname "$GTK3_INI")"
    touch "$GTK3_INI"
    if grep -q "^$1[[:space:]]*=" "$GTK3_INI"; then
        sed -i "s|^$1[[:space:]]*=.*|$1=$2|" "$GTK3_INI"
    elif grep -q '^\[Settings\]' "$GTK3_INI"; then
        sed -i "/^\[Settings\]/a $1=$2" "$GTK3_INI"
    else
        printf '[Settings]\n%s=%s\n' "$1" "$2" >>"$GTK3_INI"
    fi
}

# The canberra GTK module turns widget signals into sound-theme lookups.
# Keep any modules the user already loads and only add ours once.
gtk3_add_module() { # module
    mkdir -p "$(dirname "$GTK3_INI")"
    touch "$GTK3_INI"
    if grep -q "^gtk-modules[[:space:]]*=.*$1" "$GTK3_INI"; then
        return 0
    fi
    if grep -q '^gtk-modules[[:space:]]*=' "$GTK3_INI"; then
        if grep -q '^gtk-modules[[:space:]]*=[[:space:]]*[^[:space:]]' "$GTK3_INI"; then
            sed -i "s|^gtk-modules[[:space:]]*=[[:space:]]*\(.*\)|gtk-modules=$1:\1|" "$GTK3_INI"
        else
            sed -i "s|^gtk-modules[[:space:]]*=.*|gtk-modules=$1|" "$GTK3_INI"
        fi
    else
        gtk3_setting gtk-modules "$1"
    fi
}

# Merge the theme's terminal profile into the user's terminalrc. Keys that
# are not in the theme (for example a custom colour scheme) are left alone.
merge_terminalrc() { # source
    mkdir -p "$TERMINAL_DIR"
    if [ ! -f "$TERMINAL_DIR/terminalrc" ]; then
        cp "$1" "$TERMINAL_DIR/terminalrc"
        return 0
    fi
    if ! grep -q '^\[Configuration\]' "$TERMINAL_DIR/terminalrc"; then
        printf '[Configuration]\n' >>"$TERMINAL_DIR/terminalrc"
    fi
    while IFS= read -r line; do
        case "$line" in
            ''|'['*) continue ;;
            *=*) ;;
            *) continue ;;
        esac
        key=${line%%=*}
        if grep -q "^$key=" "$TERMINAL_DIR/terminalrc"; then
            sed -i "0,/^$key=/s|^$key=.*|$line|" "$TERMINAL_DIR/terminalrc"
        else
            sed -i "/^\[Configuration\]/a $line" "$TERMINAL_DIR/terminalrc"
        fi
    done <"$1"
}

# Panel plugin ids of the clock plugins in the current layout.
clock_plugins() {
    xfconf-query -c xfce4-panel -l 2>/dev/null \
        | sed -n 's|^/plugins/\(plugin-[0-9][0-9]*\)$|\1|p' \
        | while read -r plugin; do
            if [ "$(xfconf-query -c xfce4-panel -p "/plugins/$plugin" 2>/dev/null)" = clock ]; then
                printf '%s\n' "$plugin"
            fi
        done
}

# Loading a panel profile resets the whole xfce4-panel channel, clock format
# included. Remember the user's format(s) before the load and put them back
# afterwards: the theme changes the look, never the time format.
CLOCK_FORMATS=
cleanup_formats() { [ -z "$CLOCK_FORMATS" ] || rm -f "$CLOCK_FORMATS"; }
trap cleanup_formats EXIT

save_clock_formats() {
    CLOCK_FORMATS=$(mktemp) || { CLOCK_FORMATS=; return 0; }
    for plugin in $(clock_plugins); do
        xfconf-query -c xfce4-panel -p "/plugins/$plugin/digital-format" \
            2>/dev/null >>"$CLOCK_FORMATS" || true
    done
    if [ ! -s "$CLOCK_FORMATS" ]; then
        rm -f "$CLOCK_FORMATS"
        CLOCK_FORMATS=
    fi
}

restore_clock_formats() {
    [ -n "$CLOCK_FORMATS" ] || return 0
    count=$(wc -l <"$CLOCK_FORMATS")
    i=1
    for plugin in $(clock_plugins); do
        format=$(sed -n "${i}p" "$CLOCK_FORMATS")
        [ -n "$format" ] || break
        prop xfce4-panel "/plugins/$plugin/digital-format" string "$format"
        i=$((i + 1))
        [ "$i" -le "$count" ] || i=$count
    done
}

# Distributions such as Debian block bitmap fonts in fontconfig, and the
# Cronyx fonts are bitmaps. Both blocker files are checked here, before sudo
# is ever used, so the password prompt only appears when there is really
# something to rename.
BLOCKERS=
for f in 70-no-bitmaps.conf 70-no-bitmaps-except-emoji.conf; do
    if [ -e "/etc/fonts/conf.d/$f" ] || [ -L "/etc/fonts/conf.d/$f" ]; then
        BLOCKERS="$BLOCKERS $f"
    fi
done

# Do not remove an existing installation unless the release is complete:
# otherwise a truncated download would leave the user without a theme.
for path in "Theme/$NAME" "Icons/$NAME" "Sounds/$NAME" \
    Sounds/linux-classic-startup.desktop Fonts Terminal/terminalrc \
    Panel/panel.tar.bz2; do
    if [ ! -e "$SRC/$path" ]; then
        echo "error: $path is missing from $SRC; download the release again" >&2
        exit 1
    fi
done

echo "==> Installing theme, icons, cursors, sounds and fonts"
mkdir -p "$THEME_DIR" "$ICON_DIR" "$FONT_DIR" "$SOUND_DIR" "$HOME/.config/autostart"
rm -rf "$THEME_DIR/$NAME" "$ICON_DIR/$NAME" "$SOUND_DIR/$NAME"
for old in $LEGACY_ICONS; do
    rm -rf "$ICON_DIR/$old"
done
cp -a "$SRC/Theme/$NAME" "$THEME_DIR/"
cp -a "$SRC/Icons/$NAME" "$ICON_DIR/"
cp -a "$SRC/Fonts/." "$FONT_DIR/"
cp -a "$SRC/Sounds/$NAME" "$SOUND_DIR/"
if command -v canberra-gtk-play >/dev/null 2>&1; then
    cp -a "$SRC/Sounds/linux-classic-startup.desktop" "$HOME/.config/autostart/"
else
    echo "    canberra-gtk-play not found; the sound theme is installed but"
    echo "    event sounds need libcanberra-gtk3-module/gnome-session-canberra"
fi

# GTK 3 needs both the theme name and the canberra module; settings.ini is
# the only place Xfce 4.16 reads these from. The same switches are also put
# into xfconf below when a session is running.
gtk3_setting gtk-sound-theme-name "$NAME"
gtk3_setting gtk-enable-event-sounds true
gtk3_setting gtk-enable-input-feedback-sounds true
gtk3_add_module canberra-gtk-module

# Keep the terminal look consistent with the rest of the theme.
merge_terminalrc "$SRC/Terminal/terminalrc"

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f >/dev/null 2>&1 || true
fi

if [ -n "$BLOCKERS" ]; then
    echo "==> Enabling bitmap fonts (fontconfig blocks them on this system)"
    for f in $BLOCKERS; do
        if sudo mv "/etc/fonts/conf.d/$f" "/etc/fonts/conf.d/$f.bak"; then
            echo "    moved $f to $f.bak"
        else
            echo "    sudo failed; run this manually, then re-run the installer:"
            echo "      sudo mv /etc/fonts/conf.d/$f /etc/fonts/conf.d/$f.bak"
        fi
    done
fi

# xfce4-panel-profiles terminates the running panel over D-Bus and the panel
# restarts itself, so calling "xfce4-panel -r" here would only race with that
# restart.
echo "==> Loading the Xfce panel profile"
if ! have_session; then
    echo "    no running Xfce session, skipping the panel profile"
elif command -v xfce4-panel-profiles >/dev/null 2>&1; then
    save_clock_formats
    xfce4-panel-profiles load "$SRC/Panel/panel.tar.bz2"
    restore_clock_formats
else
    echo "    xfce4-panel-profiles not found, skipping panel profile"
fi

if have_session; then
    echo "==> Applying the Xfce settings"

    # One name for everything: style, window manager, icons, cursors and
    # the sound theme.
    prop xsettings /Net/ThemeName string "$NAME"
    prop xsettings /Net/IconThemeName string "$NAME"
    prop xsettings /Gtk/CursorThemeName string "$NAME"
    prop xfwm4 /general/theme string "$NAME"

    # Classic Windows 95 event sounds. The scheme intentionally leaves menu
    # and button feedback files disabled, so enabling input feedback does not
    # add clicks unless the user renames the .disabled files.
    prop xsettings /Net/SoundThemeName string "$NAME"
    prop xsettings /Net/EnableEventSounds bool true
    prop xsettings /Net/EnableInputFeedbackSounds bool true

    # Pixel fonts: Cronyx Helvetica for the UI and titles, Cronyx Courier for
    # monospace (Notepad, terminal). The sizes are picked so the requested
    # pixel size matches the bitmap exactly (8pt -> 11px, 10.5pt -> 14px),
    # otherwise GTK scales the bitmap and the text comes out blurry.
    prop xsettings /Gtk/FontName string "Helvetica 8"
    prop xsettings /Gtk/MonospaceFontName string "Courier 10.5"
    prop xfwm4 /general/title_font string "Helvetica Bold 8"

    # Notifications: the Linux Classic notification style, bottom-right
    # placement and a fully opaque window, matching the classic look.
    prop xfce4-notifyd /theme string "$NAME"
    prop xfce4-notifyd /notify-location uint 3
    prop xfce4-notifyd /initial-opacity double 1.0

    # Desktop icons: 32px, no hover tooltips.
    prop xfce4-desktop /desktop-icons/icon-size int 32
    prop xfce4-desktop /desktop-icons/show-tooltips bool false

    # Thunar: full-size square navigation buttons (classic style) and the
    # detailed list view for new folders.
    prop thunar /misc-small-toolbar-icons bool false
    prop thunar /default-view string ThunarDetailsView
    prop thunar /last-view string ThunarDetailsView
    prop thunar /last-separator-position int 136
    prop thunar /shortcuts-icon-size string THUNAR_ICON_SIZE_24
    prop thunar /last-details-view-zoom-level string THUNAR_ZOOM_LEVEL_50_PERCENT
    prop thunar /last-icon-view-zoom-level string THUNAR_ZOOM_LEVEL_100_PERCENT

    # Classic look: compositing stays on, but shadows, transparency and
    # animations are off.
    prop xfwm4 /general/use_compositing bool true
    for p in show_frame_shadow show_popup_shadow show_dock_shadow \
             title_shadow_active title_shadow_inactive zoom_desktop; do
        prop xfwm4 "/general/$p" bool false
    done
    for p in frame_opacity popup_opacity move_opacity resize_opacity \
             inactive_opacity; do
        prop xfwm4 "/general/$p" int 100
    done
    prop xsettings /Gtk/EnableAnimations bool false

    # The clock format is left alone: save_clock_formats/restore_clock_formats
    # around the panel profile load keep whatever the user had before.

    # Solid teal desktop on every monitor and workspace. The colour is set
    # directly, so no wallpaper file is needed: xfdesktop 4.16 stores it as
    # "rgba1", an array of four doubles (red, green, blue, alpha).
    for p in $(xfconf-query -c xfce4-desktop -l 2>/dev/null \
              | sed -n 's|^\(/backdrop/screen[0-9]*/monitor[^/]*/workspace[0-9]*\)/color-style$|\1|p'); do
        prop xfce4-desktop "$p/color-style" int 0
        prop xfce4-desktop "$p/image-style" int 0
        for c in rgba1 rgba2; do
            xfconf-query -c xfce4-desktop -p "$p/$c" -r 2>/dev/null || true
            xfconf-query -c xfce4-desktop -p "$p/$c" -n \
                -t double -t double -t double -t double \
                -s 0 -s 0.501960784314 -s 0.501960784314 -s 1
        done
    done

    # xfwm4 and xfdesktop watch xfconf and apply theme, font, icon size and
    # background changes live, so there is no need to restart them.
else
    echo "==> No running Xfce session: theme files installed, settings skipped"
    echo "    Log in to Xfce and run ./install.sh again to apply the settings."
fi

echo "==> Done. Running applications update through xfconf; restart any that"
echo "    still show the old theme."
