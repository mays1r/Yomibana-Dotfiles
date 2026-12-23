# Yomibana Pixel · 夜花

Дотфайлы для **CachyOS и Arch Linux** на niri и Quickshell. Основа — [AngelOS Pixel](https://github.com/MixaDoDs/AngelOS-Dotfiles/tree/58216c915228ff14fb7e1d63889cfc2cdc87ab7e) с нижней панелью и штатными сочетаниями клавиш. В Yomibana пять цветовых схем. У каждой свои светлая и тёмная палитры, рисунок на кнопке «Пуск», оформление окон, панели и Нимба.

![Argent · рабочий стол с нижней панелью и Нимбом](docs/argent.png)

| [Cinder · угли и закатное золото](docs/cinder.png) | [Vesper · кармин и тёмная слива](docs/vesper.png) |
| --- | --- |
| ![Cinder](docs/cinder.png) | ![Vesper](docs/vesper.png) |
| [Praline · сливки и клубника](docs/praline.png) | [Ramune · розовый и голубой лёд](docs/ramune.png) |
| ![Praline](docs/praline.png) | ![Ramune](docs/ramune.png) |

Иллюстрации [David Revoy, Pepper & Carrot](art/README.md) под [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Оригиналы от 2560×1600 до 4200×2625. Скриншоты сняты во вложенном niri 26.04 с Quickshell 0.3.2.

## Где всё переключается

**Super+S → Персонализация → Тема → Цветовая схема**. На первом запуске выбрана Argent. Обычные схемы AngelOS остаются в том же списке. Для светлого варианта выбери режим «Светлая» и оставь «Интерфейс днём» по цветовой схеме.

| [Настройки в Vesper](docs/settings-dark.png) | [Настройки в Praline](docs/settings-light.png) |
| --- | --- |
| ![Тёмные настройки](docs/settings-dark.png) | ![Светлые настройки](docs/settings-light.png) |

- **Нимб → Облик → Цвет Нимба** — [по схеме, основной акцент, второй акцент или оригинал](docs/halo.png). Анимации, кот и музыкальные эффекты работают как в Pixel.
- **Обои цветовой схемы** меняют только общий фон. Отключи переключатель, чтобы закрепить картинку. Свой фон вне `~/Pictures/Yomibana` сохраняется при смене схемы. Выборы для отдельных экранов и рабочих столов имеют приоритет.
- **Панель задач → Значок → По схеме** возвращает эмблему темы. Можно выбрать любую штатную.
- **Super+Shift+Return** открывает обои, **Super+T** запускает Kitty, **Super+Slash** показывает подсказки. В окне niri вместо Super используй Alt.

## Попробовать в браузере

[Создать GitHub Codespace с Yomibana](https://codespaces.new/mays1r/Yomibana-Dotfiles?ref=main)

1. Выбери ветку `main` и нажми **Create codespace**. При первом запуске дождись сборки Arch Linux и появления порта 6080.
2. В терминале Codespace выполни `cat ~/.yomibana-demo/password`.
3. Открой **Ports → 6080 → Open in Browser** и введи пароль noVNC. При новом запуске сервера пароль меняется. Оставь порт **Private**. При ошибке 502 дождись окончания запуска и проверь сервер командой `curl -I http://127.0.0.1:6080/vnc.html`.
4. Щёлкни по рабочему столу и нажми **Alt+S** для настроек. Если браузер забирает сочетание, открой настройки через меню «Пуск».
5. После проверки останови машину через [Codespaces → … → Stop codespace](https://github.com/codespaces), чтобы не расходовать время. Хранение остановленного Codespace тоже учитывается в квоте.

В контейнере используется программная графика Mesa и виртуальный экран 1280×800. Можно оценить оформление, но производительность видеокарты, звук и управление питанием ноутбука здесь не проверяются. Если сервер остановился, запусти из корня проекта `bash .devcontainer/start.sh`. Журнал — `tail -50 ~/.yomibana-demo/log`. Для существующего Codespace после получения этой версии вызови **Codespaces: Rebuild Container**.

## Установка

Запускай из обычного профиля. Проверь наличие базовых пакетов. Если Qt Multimedia уже настроен с другим бэкендом, оставь его. Для дополнительных функций см. [список компонентов AngelOS](engine/packages/angelos.txt).

```sh
sudo pacman -S --needed git niri quickshell python kitty dbus xdg-utils qt6-5compat qt6-imageformats qt6-multimedia qt6-multimedia-ffmpeg libjpeg-turbo jq
git clone https://github.com/mays1r/Yomibana-Dotfiles.git
cd Yomibana-Dotfiles
sh install.sh --check
sh install.sh
~/.local/bin/yomibana preview
```

Для звука пригодятся PipeWire и WirePlumber, для клавиш ноутбука и мультимедиа — brightnessctl и playerctl, для буфера и снимков — wl-clipboard, cliphist, grim и slurp. Сохрани уже работающий звуковой стек. Раскладки по умолчанию — US, RU, UA с Alt+Shift.

Закрой окно предпросмотра перед отдельным запуском. Со свободного TTY выполни `~/.local/bin/yomibana start`. Проверка конфигурации — `~/.local/bin/yomibana doctor`. Старые имена команд `full-preview`, `full` и `full-check` тоже работают.

**Профиль** живёт в `~/.local/share/yomibana-pixel`. Внутри сеанса это домашний каталог, включая документы, приложения и их настройки. Компоненты используют внутренние имена AngelOS для совместимости. Системные устройства, питание и часть служб общие. В предпросмотре команды выключения и перезагрузки действуют на компьютер. Для выхода из окна закрой его средствами основного рабочего стола.

### Обновление с прошлой версии

Выйди из Yomibana. В обычном сеансе перейди в каталог существующего клона. Команду удаления выполняй только для ранее установленной Yomibana.

```sh
git pull --ff-only
~/.local/bin/yomibana uninstall
sh install.sh --check
sh install.sh
~/.local/bin/yomibana preview
```

Старый Full остаётся в `~/.local/share/yomibana-full`. Копия Standalone лежит в `~/.local/state/yomibana/backup-*`. Перенеси нужные документы вручную. При удалении Pixel команда `~/.local/bin/yomibana uninstall` сохраняет весь профиль рядом в `yomibana-pixel-backup-*`. Ссылки на прошлые версии — [Full v1](https://github.com/mays1r/Yomibana-Dotfiles/tree/yomibana-full-v1) и [Standalone v1](https://github.com/mays1r/Yomibana-Dotfiles/tree/yomibana-standalone-v1).

## Что изменено в исходниках

[Оболочка](engine/.config/quickshell/angelos) включает [палитры](engine/.config/quickshell/angelos/config/Theme.qml), [GLSL-шейдеры](engine/.config/quickshell/angelos/shaders), [шаблоны оформления приложений](engine/.config/quickshell/angelos/templates) и [настройки](engine/.config/quickshell/angelos/modules/settings/catalog). Исходные [профили клавиш](engine/.config/niri/cfg) сохранены. Используй только корневой установщик Yomibana. Скрипт внутри engine предназначен для установки AngelOS в основной профиль.

Для i3-1215U с Intel UHD сокращены SVG-описания значков, устранен полный сброс их кеша при заполнении и исправлена циклическая зависимость ширины индикатора рабочих столов. Размытие, переходы и штатные шейдеры сохранены. Автоэкономия отключена в новом профиле, её можно включить для работы от батареи. Тесты — `python3 tests/install.py` и `node tests/icons.mjs`.

Проверен оконный запуск. Сеанс на физическом TTY, энергопотребление, звук, порталы и устройства конкретного ноутбука требуют проверки на месте. В профиль не ставятся драйверы, экран входа и системные службы AngelOS. Игра выключена по умолчанию.

[Лицензия AngelOS](engine/LICENSE) · [Сторонние компоненты](engine/THIRD-PARTY.md) · [Авторы и источники обоев](art/README.md)
