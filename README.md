# my-dotfiles — Void Linux / ThinkPad

Ветка `void-linux` переносит оформление bspwm с Ubuntu на Void Linux x86_64 glibc.
Исходные цвета, прозрачность Alacritty, 10 рабочих столов, горячие клавиши,
темы Rofi и коллекция обоев сохранены. Система: ThinkPad E16 Gen 3,
Intel Core Ultra 7 265U, Intel Graphics, X11. Ветка master не требуется для установки.

## 1. До удаления Ubuntu

Проверь Wi-Fi, Bluetooth, звук, микрофон, яркость, внешний монитор и сон на свежем
Live ISO Void x86_64 glibc. Сохрани данные на отдельный диск. Установщик ниже
не размечает диски и не устанавливает ОС/GRUB.

На Ubuntu сохрани список пакетов и важные файлы:
```bash
apt-mark showmanual > ~/ubuntu-manual-packages.txt
snap list > ~/ubuntu-snap-packages.txt
```

Отдельно сохрани проекты, незапушенные коммиты, Obsidian vault,
`~/.p10k.zsh`, `~/.config/fastfetch`, `~/.config/git`, `~/.gitconfig`,
`~/bin`, `~/.local/bin`, `~/.local/share/fonts`, `~/.icons`,
`~/.local/share/icons`, настройки GTK, браузер и личные файлы.
SSH/GPG-ключи храни в защищённом бэкапе, **не в публичном GitHub**.
Конфиг Fastfetch и точные настройки Powerlevel10k отсутствовали в master;
скрипт их не придумывает вместо тебя.

## 2. Чистый Void

Используй свежий [Base ISO (x86_64 glibc)](https://voidlinux.org/download/).
После установки и загрузки установленной системы подключи интернет.
Установи git и sudo из локальной root-сессии, если отсутствуют, и настрой
sudo для своего обычного пользователя. Обнови систему:
```bash
sudo xbps-install -Su
# Если обновился сам XBPS, повтори:
sudo xbps-install -Su
sudo xbps-install -S git
```

## 3. Установка окружения

Запускай из обычной учётной записи в локальной TTY, не через sudo:
```bash
git clone -b void-linux --single-branch https://github.com/flinteus/my-dotfiles.git ~/my-dotfiles
cd ~/my-dotfiles
bash install.sh --dry-run
bash install.sh --extras
```

- `--dry-run`: вывод плана без записи.
- `--extras`: установка Oh My Zsh, Powerlevel10k и двух плагинов из upstream Git.
  Без флага zsh работает и без них; существующие каталоги не обновляются.
- `--configs-only`: только пользовательские конфиги, без XBPS и runit.
- `--switch-network`: разрешить отключение конфликтующих сетевых служб
  перед запуском NetworkManager. Выполнять только локально: связь может пропасть.
- Скрипт сначала проверяет разрешимость списка пакетов через XBPS.
- Текущие конфиги, скрипты и каталог обоев перемещаются в приватный каталог
  `~/.dotfiles-backup.XXXXXXXX`. Репозиторий не должен находиться внутри
  `~/.config`, `~/.local/bin` или `~/Pictures/wallpapers`.
- Конфиги копируются, а не связываются с клоном: будущие правки синхронизируй
  вручную. Используется обычный `~/.config`.

Для возврата: посмотри напечатанный путь бэкапа; перемести новые конфиги
в отдельное место и скопируй нужные сохранённые файлы обратно на исходные пути.
Бэкап не откатывает системные пакеты и службы.

## 4. Службы runit и сеть

По умолчанию включаются dbus, elogind, bluetoothd и (если нет конфликтов)
NetworkManager. Пользователь добавляется к существующим группам network,
bluetooth и video. Если старый dhcpcd/wpa_supplicant/iwd активен, скрипт
не отключает его без явного флага.

```bash
# Только из локальной TTY при необходимости сменить сетевую службу:
sudo bash scripts/setup-services.sh "$(id -un)" --switch-network
nmtui
sudo sv status dbus elogind bluetoothd NetworkManager
```

При проблемах с сетью проверь `ip link`, `rfkill list` и `nmcli device status`.
Если переход на NetworkManager не удался, останови его, удали только его
ссылку из /var/service и восстанови ссылку на ранее использовавшуюся службу
из /etc/sv, затем запусти её через sv up.

PipeWire запускается **от пользователя**, внутри D-Bus-сессии, а не как
root-служба. Устанавливаются конфиги WirePlumber и PulseAudio-совместимости
из пакетных примеров Void. Не запускай параллельно PulseAudio.

## 5. Intel, прошивки и первое включение

Список пакетов включает актуальное ядро `linux`, Mesa, прошивки Intel и SOF.
Не заставляет использовать старый Intel DDX вместо modesetting.
Для микрокода отдельно включи nonfree (если согласен на несвободную прошивку):
```bash
sudo xbps-install -S void-repo-nonfree
sudo xbps-install -S intel-ucode
# Выведи установленные пакеты ядра:
xbps-query -l | grep -E ' linux[0-9]+\.[0-9]+-'
# Для каждого нужного ядра выполни xbps-reconfigure -f linuxX.Y
# (замени X.Y на его фактическую версию, не версию из Ubuntu).
```
См. [микрокод и initramfs](https://docs.voidlinux.org/config/firmware.html).
Не удаляй рабочее ядро, пока не проверишь загрузку нового.

Перезагрузи компьютер после установки и изменения групп. Войди в TTY:
```bash
startx
```
Для выбора zsh как оболочки: `chsh -s "$(command -v zsh)"`, затем
перезайди в систему. Восстанови `~/.p10k.zsh` или запусти `p10k configure`.
Установщик не включает автологин и не меняет загрузчик.

## 6. Проверки после запуска

```bash
uname -r
lspci -k
xrandr
nmcli device status
wpctl status
pactl info
bluetoothctl show
brightnessctl
ls /sys/class/power_supply
fc-match 'JetBrainsMono Nerd Font'
```

Проверь воспроизведение и запись звука, подключение Sony WH-1000XM4,
переключение профилей Bluetooth через pavucontrol, функциональные клавиши
ThinkPad, suspend/resume и внешний монитор. При проблемах звука проверь
`dmesg` (через sudo) на сообщения SOF и наличие ALSA-устройств.
При чёрном экране проверь логи Xorg и временно закомментируй запуск Picom.
Лог Polybar: `~/.local/state/my-dotfiles/polybar.log`.

Polybar автоматически выбирает основной монитор, Wi-Fi, батарею,
подсветку и по возможности температурный датчик CPU. Панель только на
основном экране, как при исходном запуске bspwmrc; внешний экран проверяй
через xrandr и при необходимости назначь его primary. Управление громкостью
переведено на PipeWire/PulseAudio. Rofi использует candy-icons при наличии,
иначе Papirus. Для полного совпадения восстанови исходные шрифты
Museo Sans / Material Design Icons и свои темы.

## Горячие клавиши

| Клавиши | Действие |
| --- | --- |
| Super + Enter | Alacritty |
| Super + Space | Rofi |
| Super + Shift + C | Закрыть окно |
| Super + 1..0 | Рабочие столы |
| Super + W | Случайные обои + цвета терминала |
| Super + P | Скриншот области |
| Super + Alt + R | Перезапуск bspwm |
| Super + Alt + Q | Выход из bspwm |
| Alt + Shift | Переключение RU/US |
| XF86 Audio/Brightness | Звук и яркость |

Обои: `~/Pictures/wallpapers` (или WALLPAPER_DIR для random-wallpaper).
Команды `change_wall` и `randw` работают через самостоятельные скрипты;
Pywal обновляет импортируемый Alacritty colors.toml, не переписывая основной конфиг.

## Пакеты и ограничения

- `packages/void.txt` — основной список.
- `packages/void-optional.txt` — дополнительные программы, устанавливать по необходимости.
  TLP можно настроить отдельно по документации; не совмещай его с другим
  менеджером энергопотребления. Rust/Cargo и Python можно также ставить
  через привычные инструменты разработки.
- `packages/void-nonfree.txt` — отдельно устанавливаемый Intel microcode.
- `packages/ubuntu.txt` — справочное соответствие, не полный экспорт старой системы.
- Obsidian, Яндекс Музыка и pokemon-colorscripts устанавливаются отдельно;
  их исходные бинарники не входят в репозиторий. Не отключай sandbox Electron.
- LazyVim затем скачивает плагины из сети; проверь `:checkhealth`.
- Установка проверена статически и тестом копирования конфигов; физический
  ThinkPad и полная установка XBPS требуют отдельного теста. Это не образ ОС.

Документация Void:
[runit](https://docs.voidlinux.org/config/services/index.html) ·
[NetworkManager](https://docs.voidlinux.org/config/network/networkmanager.html) ·
[PipeWire](https://docs.voidlinux.org/config/media/pipewire.html) ·
[Intel](https://docs.voidlinux.org/config/graphical-session/graphics-drivers/intel.html) ·
[elogind](https://docs.voidlinux.org/config/session-management.html).
