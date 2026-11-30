# zeppos-russian-keyboard — правила для агентов

Общие правила — `~/ai/AGENTS.md`, прочитай его первым. Что это и как устроено — `README.md`.

Форк `ARTEMIY-FCC/zeppos-russian-keyboard` (remote `upstream`): русская клавиатура для Zepp OS (API 4.2),
владелец ставит её на Amazfit Bip 6 для ответов на сообщения.

## Карта

- `data-widget/index.page.js` — сама клавиатура (раскладка, подсказки, кнопки); наши правки помечены `[barsickot]`.
- `data-widget/index.layout.js` — стили; `index.[rs].layout.js` — выбор по форме экрана.
- `page/index.js` — экран приложения: как включить клавиатуру в настройках часов.
- `assets/default.{s,r,b}/image/` — значки 64×64 (белый контур на прозрачном); `app.json` — манифест.
- `scripts/install.sh` — сборка и установка через Developer Bridge; `docs/journal.md` — журнал (новые сверху).

## Типовые задачи

| Задача | Как | Что проверить |
|---|---|---|
| Поставить на часы | `scripts/install.sh` (экран Bridge в Zepp открывает владелец) | `Install lite app result: success` |
| Проверить | на часах: ответ на сообщение → глобус → русская | проверяет владелец |
| Взять обновления автора | `git fetch upstream`, слить в ветку | правки `[barsickot]` целы |

## Правила проекта

- Правки автора не переписывать без нужды; свои — помечать `[barsickot]`, чтобы сливать с оригиналом.
- API клавиатуры (`keyboard`, `inputType`) сверять с docs.zepp.com → Custom Keyboard. Клавиатуре Zepp запрещает
  BLE и связь с телефоном — сеть и сервер из неё недоступны.
- На Bip 6 нет `isEnabled`, `isSelected`, `gotoSettings` — вызывать только через проверку наличия.
- Лицензии у оригинала нет: форк для себя, код в другие проекты не копировать.
