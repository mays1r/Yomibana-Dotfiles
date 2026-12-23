# Yomibana · 夜花

Самостоятельный рабочий стол для Arch Linux и CachyOS на **niri + Quickshell**. Внизу — панель с рабочими столами, приложениями и треем. Нажми на цветок, чтобы сменить тему или включить таймер на 25 или 50 минут.

![Yomibana в теме Sakura — панель, часы и выбор темы](docs/sakura.png)

**Sakura** — последний поезд на закате. **[Neko](docs/neko.png)** — ночное кафе под дождём. **[Eclipse](docs/eclipse.png)** — рыцарь и багровое затмение. Вместе с обоями меняются цвета панели, часов, рамок окон и новых окон Kitty.

## Попробовать в окне

Установи [зависимости](docs/guide.md), затем выполни в терминале графического сеанса следующие команды.

```sh
git clone https://github.com/mays1r/Yomibana-Dotfiles.git
cd Yomibana-Dotfiles
sh install.sh --check
sh install.sh
~/.local/bin/yomibana preview
```

Для отдельного сеанса войди в свободный TTY и запусти `~/.local/bin/yomibana start`. Установщик работает без sudo. Конфигурация niri лежит в `~/.config/yomibana/`. Текущий конфиг niri остаётся на месте.

| Клавиши | Действие |
| --- | --- |
| Super + Space | Поиск приложений |
| Super + Y | Темы и фокус |
| Super + Shift + Y | Следующая тема |
| Super + T | Терминал Kitty |
| Super + Shift + E | Выйти с подтверждением |

В окне предпросмотра используй **Alt** вместо Super. [Зависимости, остальные клавиши и удаление](docs/guide.md)

Скриншоты сняты в запущенном вложенном сеансе niri 26.04 с Quickshell 0.3.2.
