# Yomibana · 夜花

Аниме-дотфайлы для **Arch Linux и CachyOS** на niri + Quickshell. В режиме **Full** работает оболочка AngelOS с нижней панелью Pixel. Цветок открывает три темы Yomibana, регулировку анимаций и таймер фокуса. Правая кнопка мыши переключает тему.

![Eclipse с открытым меню Yomibana Full](docs/full-eclipse.png)

| [Sakura · Последний поезд](docs/full.png) | [Neko · Кафе после дождя](docs/full-neko.png) |
| --- | --- |
| ![Sakura](docs/full.png) | ![Neko](docs/full-neko.png) |

## Запуск Full

Установи [зависимости](docs/guide.md). Если Yomibana уже установлена, см. [обновление](docs/guide.md#обновление).

```sh
git clone https://github.com/mays1r/Yomibana-Dotfiles.git
cd Yomibana-Dotfiles
sh install.sh --check
sh install.sh
~/.local/bin/yomibana full-check
~/.local/bin/yomibana full-preview
```

Для запуска с TTY закрой предпросмотр и выполни `~/.local/bin/yomibana full`. В окне используй Alt вместо Super. **Super+Y** открывает меню, **Super+Shift+Y** меняет тему, **Super+Ctrl+Y** управляет виджетом часов, **Super+Shift+E** завершает сеанс с подтверждением.

Full использует собственный домашний каталог `~/.local/share/yomibana-full`. Внутри него приложения видят отдельные настройки и документы. Системные службы и устройства остаются общими. Команды питания в Full могут затронуть весь компьютер, в том числе при предпросмотре.

В [vendor/angelos](vendor/angelos) сохранён полный снимок [MixaDoDs/AngelOS-Dotfiles](https://github.com/MixaDoDs/AngelOS-Dotfiles/tree/58216c915228ff14fb7e1d63889cfc2cdc87ab7e) с [лицензией](vendor/angelos/LICENSE) и [условиями сторонних компонентов](vendor/angelos/THIRD-PARTY.md). Изменения Yomibana находятся в [full](full). Запускай установщик из корня Yomibana. Вложенный установщик AngelOS рассчитан на изменение основного профиля.

## Standalone

Самостоятельный рабочий стол для Arch Linux и CachyOS на **niri + Quickshell**. Внизу — панель с рабочими столами, приложениями и треем. Нажми на цветок, чтобы сменить тему или включить таймер на 25 или 50 минут.

![Yomibana в теме Sakura — панель, часы и выбор темы](docs/sakura.png)

**Sakura** — последний поезд на закате. **[Neko](docs/neko.png)** — ночное кафе под дождём. **[Eclipse](docs/eclipse.png)** — рыцарь и багровое затмение. Вместе с обоями меняются цвета панели, часов, рамок окон и новых окон Kitty.

### Попробовать Standalone в окне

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
