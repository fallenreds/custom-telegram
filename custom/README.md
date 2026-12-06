# Custom Telegram

Форк Telegram Desktop с одним изменением: **до 100 аккаунтов** в одном приложении
вместо 3 (6 с Premium). Правка — `Telegram/SourceFiles/main/main_domain.h`.

Собирается как отдельное Flatpak-приложение `io.github.fallenreds.CustomTelegram`
(в меню — «Custom Telegram») и ставится рядом с официальным Telegram, не трогая его
данные. Данные этой сборки — в `~/.var/app/io.github.fallenreds.CustomTelegram/`.

## Сборка

```bash
./custom/build.sh            # 3 потока, ~4–6 часов при первой сборке
JOBS=6 ./custom/build.sh     # быстрее, если хватает ОЗУ (~2 ГБ на поток)
```

Нужно: `flatpak`, ~40 ГБ свободного места (кэш — `~/.cache/custom-telegram-build`;
не удалять: без него следующая сборка снова пойдёт с нуля). Первая сборка компилирует Qt и WebRTC; повторные
быстрее за счёт ccache.

Запуск: `flatpak run io.github.fallenreds.CustomTelegram` или «Custom Telegram» в меню.

## Обновление до новой версии Telegram

1. Синхронизировать форк: `gh repo sync fallenreds/custom-telegram --source telegramdesktop/tdesktop --branch dev`.
2. Создать ветку от коммита нового релиза (тег `vX.Y.Z` в `telegramdesktop/tdesktop`)
   и перенести на неё коммит с правкой лимита (`git cherry-pick`).
3. Взять свежие `org.telegram.desktop.yml`, `tdesktop.yml`, `tdesktop_rust.yml` из
   <https://github.com/flathub/org.telegram.desktop> и повторить в них отличия этого
   манифеста: `id`, `rename-*`, `post-install` и источник `tdesktop` (URL форка + коммит).
4. `./custom/build.sh`.

## Ограничения

- Автообновлений нет: новая версия — только пересборкой.
- Лимит снят в клиенте. Если Telegram начнёт проверять число аккаунтов на сервере,
  правка перестанет работать.
- Ограничения сервера (добавление людей в группы, флуд-лимиты, `PEER_FLOOD`) эта
  сборка не меняет.
