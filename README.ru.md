<p align="center">
  <img src="README/computer.png" alt="Linux Classic" width="128"/>
</p>

<h1 align="center">Linux Classic</h1>

<p align="center">
  Тема рабочего стола в стиле Windows 95 для Xfce 4.16.<br>
  GTK 2 / GTK 3 / xfwm4, иконки Tux, курсоры X11 и пиксельные bitmap-шрифты.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPLv3-blue.svg" alt="License: GPL v3"/></a>
  <a href="https://xfce.org/"><img src="https://img.shields.io/badge/Xfce-4.16-2284F2.svg" alt="Xfce 4.16"/></a>
  <a href="https://www.gtk.org/"><img src="https://img.shields.io/badge/GTK-2%20%2B%203-7FE729.svg" alt="GTK 2 и 3"/></a>
  <a href="https://www.x.org/"><img src="https://img.shields.io/badge/X11-cursors-FF7F2A.svg" alt="Курсоры X11"/></a>
  <a href="https://github.com/ikhlasulov/linux-classic/releases"><img src="https://img.shields.io/github/v/release/ikhlasulov/linux-classic?label=release" alt="Последний релиз"/></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.ru.md">Русский</a>
</p>

## Обзор

**Linux Classic** — свободная тема полного преображения (total conversion),
которая превращает Xfce 4.16 в классическую рабочую станцию: филёнчатые
виджеты GTK 2 и GTK 3, квадратные рамки окон, однотонный бирюзовый рабочий
стол, пиксельные шрифты Cronyx и классические курсоры 95-х. Одно имя —
`Linux-Classic` — выбирает тему GTK, тему оконного менеджера, тему иконок и
тему курсоров.

Всё устанавливается в домашний каталог. Единственное общесистемное изменение
затрагивает дистрибутивы, в которых fontconfig блокирует bitmap-шрифты
(например, Debian): установщик отключает блокирующее правило, чтобы шрифты
Cronyx заработали.

## Скриншоты

<p align="center">
  <a href="README/first.png"><img src="README/first.png" alt="Рабочий стол Linux Classic с Mousepad, Thunar и меню Whisker" width="49%"/></a>
  <a href="README/second.png"><img src="README/second.png" alt="Контекстное меню рабочего стола и каскадное меню приложений Linux Classic" width="49%"/></a>
</p>

## Возможности

- **Темы GTK 2 и GTK 3** — объёмные филёнчатые кнопки, меню, вкладки, полосы
  прокрутки и поля ввода, со стилями для службы уведомлений.
- **Рамки xfwm4** — заголовки в стиле Windows 95 с попиксельными кнопками,
  плюс тема Metacity для Flashback и MATE.
- **Тема иконок** — на основе Chicago95, с Tux: растровые 16–256 px и
  масштабируемые SVG; кнопка «Пуск» (Tux) в Whisker Menu уже встроена.
- **Курсоры X11** — классический набор курсоров 95-х, распространяется под тем
  же именем `Linux-Classic`, что и иконки.
- **Пиксельные bitmap-шрифты** — Cronyx Cyrillic (аналоги Helvetica, Courier
  и Times), а также Less и More Perfect DOS VGA.
- **Профиль панели** — Whisker Menu, классический список задач, системный
  трей и часы.
- **Обои** — однотонный бирюзовый цвет рабочего стола той эпохи (`#008080`);
  файл изображения не нужен.
- **Системные звуки** — звуковая схема Windows 95 из Chicago95: приветственная
  мелодия, звуки диалогов, корзины, входа и выхода, установленные как тема
  звуков `Linux-Classic`.
- **Профиль терминала** — Xfce Terminal с системным пиксельным шрифтом,
  блочным курсором, без мигания и звукового сигнала, вкладками сверху и окном
  80×24 по умолчанию.
- **Установщик** — один `./install.sh` ставит всё и настраивает Xfce: шрифты,
  размеры иконок, композитинг, уведомления, звуки, терминал, виды Thunar, фон
  рабочего стола.

## Установка

### Установщик (рекомендуется)

```bash
tar -xJf linux-classic.tar.xz
cd linux-classic
./install.sh
```

Установщик копирует тему в домашний каталог, загружает профиль панели и
применяет настройки Xfce через `xfconf-query`. Если fontconfig блокирует
bitmap-шрифты, установщик отключает блокирующее правило с помощью `sudo`,
запрашивая пароль только при необходимости.

Тема звуков устанавливается в `~/.local/share/sounds/Linux-Classic` и
включается в Xfce 4.16 через XSETTINGS и `settings.ini` GTK. Встроенного звука
входа в Xfce нет, поэтому установщик также добавляет
`~/.config/autostart/linux-classic-startup.desktop`, который проигрывает
приветственную мелодию. Удалите этот файл, если хотите входить в систему
молча.

Установщик также объединяет `Terminal/terminalrc` с
`~/.config/xfce4/terminal/terminalrc`. Ключи, которых нет в теме, например
пользовательская цветовая схема терминала, сохраняются.

После завершения установки **выйдите из сеанса Xfce и войдите снова**.
Некоторые приложения и компоненты рабочего стола сохраняют старую тему,
шрифты и курсоры до перезапуска; новый сеанс применяет всё согласованно.

### Вручную

```bash
cp -a Theme/Linux-Classic  ~/.themes/
cp -a Icons/Linux-Classic  ~/.icons/
cp -a Sounds/Linux-Classic ~/.local/share/sounds/
cp -a Fonts/.              ~/.local/share/fonts/
fc-cache -f
```

Затем выберите `Linux-Classic` в «Внешнем виде» (стиль и иконки), в «Оконном
менеджере» и в «Мыши» (тема курсора), а шрифты установите в `Helvetica 8` /
`Courier 10.5`. Фон рабочего стола сделайте сплошным цветом `#008080`.

Для темы звуков включите оба параметра событийных звуков в «Внешний вид» →
«Настройки» и выберите тему:

```bash
xfconf-query -c xsettings -p /Net/SoundThemeName -s Linux-Classic
xfconf-query -c xsettings -p /Net/EnableEventSounds -s true
xfconf-query -c xsettings -p /Net/EnableInputFeedbackSounds -s true
```

GTK также нужны `gtk-sound-theme-name=Linux-Classic` и
`gtk-modules=canberra-gtk-module` в `~/.config/gtk-3.0/settings.ini`.

Файлы `*.disabled` — это «молчаливые» заглушки Chicago95. Переименуйте
нужный в `.wav`, чтобы включить событие: например, `button-pressed.disabled`
в `button-pressed.wav`.

Для терминала скопируйте `Terminal/terminalrc` в
`~/.config/xfce4/terminal/terminalrc` (или объедините только нужные ключи) и
перезапустите Xfce Terminal:

```bash
mkdir -p ~/.config/xfce4/terminal
cp Terminal/terminalrc ~/.config/xfce4/terminal/terminalrc
```

### Bitmap-шрифты в Debian и подобных

В некоторых дистрибутивах fontconfig отвергает bitmap-шрифты — а шрифты
Cronyx именно такие. Установщик сделает это автоматически; вручную это
выглядит так:

```bash
sudo mv /etc/fonts/conf.d/70-no-bitmaps.conf /etc/fonts/conf.d/70-no-bitmaps.conf.bak
```

Если в вашей системе вместо него `70-no-bitmaps-except-emoji.conf`,
переименуйте таким же образом этот файл.

## Обновление

Скачайте новый релиз и снова запустите `./install.sh`; либо замените
перечисленные выше каталоги и выполните `fc-cache -f`. Тема звуков, файл
автозапуска и профиль терминала тоже обновятся. После обновления выйдите из
сеанса Xfce и войдите снова — так же, как после первой установки.

## Структура проекта

```text
Theme/Linux-Classic   темы GTK 2, GTK 3, xfwm4, Metacity и уведомлений
Icons/Linux-Classic   тема иконок вместе с курсорами — одно имя на всё
Sounds/Linux-Classic  звуковая тема Windows 95 (WAV)
Terminal/terminalrc   внешний вид и поведение Xfce Terminal
Fonts/cronyx          bitmap-шрифты Cronyx Cyrillic (OTB)
Fonts/vga             шрифты Less/More Perfect DOS VGA (TTF)
Panel/                бэкап раскладки панели для xfce4-panel-profiles
README/first.png      рабочий стол с Mousepad, Thunar и меню Whisker
README/second.png     контекстные меню рабочего стола и приложений
install.sh            установщик
README/computer.png   маскот этого README
```

## Благодарности

Linux Classic — переработка темы **Chicago95** от grassmunk: темы GTK, рамки
оконного менеджера, набор иконок, набор курсоров, оформление панели и системные
звуки взяты из проекта
[Chicago95](https://github.com/grassmunk/Chicago95), который, в свою очередь,
основан на теме Xfce-Redmond от dbbolton.

> Linux Classic — независимый проект. Он не связан с авторами Chicago95, не
> одобрен и не поддерживается ими.

Сторонние компоненты:

- **Тема, иконки, курсоры, ресурсы панели и системные звуки**: производные от
  [Chicago95](https://github.com/grassmunk/Chicago95) от grassmunk
  (GPL-3.0+/MIT), на основе Xfce-Redmond от dbbolton. Звуковые файлы — это
  классическая схема Windows 95, распространяемая вместе с Chicago95.
- **Шрифты Cronyx Cyrillic**: классические bitmap-шрифты X11 для KOI8-R,
  переведённые в формат OTB.
- **Шрифты DOS VGA**: Less Perfect DOS VGA и More Perfect DOS VGA от VileR
  ([int10h.org](https://int10h.org/oldschool-pc-fonts/)).

## Лицензия

Copyright (C) 2026 Ikhlasulov.

Linux Classic — свободное программное обеспечение: вы можете распространять и
изменять его на условиях **GNU General Public License версии 3 или более
поздней**. Полный текст — в [LICENSE](LICENSE). Сторонние компоненты описаны
в [CREDITS](CREDITS).

## Автор

**Ikhlasulov** — [github.com/ikhlasulov](https://github.com/ikhlasulov)

Приветствуются участие, сообщения об ошибках и скриншоты.
