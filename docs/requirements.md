# Соответствие финальному заданию

Исходники нового приложения подготовлены отдельно от SaparGo. Повторно использованы только разрешённые общие API/error/storage helpers, общий AsyncButton, LoadState, JsonFields и проверка слоёв; функциональные модели, репозитории, Notifier и экраны написаны заново.

| Требование | Реализация или подтверждение |
| --- | --- |
| F1 | catalogue, screenings, profile: свои модели, репозитории, Notifier, screens, test; TEAM.md задаёт план владельцев |
| F2 | восемь доступных экранов; пустая коллекция направляет в каталог |
| F3 | FakeSessionRepository → secure storage → auth gate; ApiClient 401 вызывает expire; widget-тест проверяет сброс detail-route |
| F4 | CatalogueNotifier.search: Timer 400 ms; OMDb HTTPS /?s=...&page=1; отдельный тест debounce |
| F5 | ScreeningProgram.join проверяет showId и соединяет оба ресурса; model-тест и program-тест |
| F6 | каталог grid и встречи в две колонки при 600 px; тесты крупного шрифта; theme dark |
| F7 | диалоги перед удалением и выходом, busy, проверки форм, четыре состояния |
| F8 | OMDb + json-server 0.17.4; настоящие запросы подтверждены docs/omdb-network.txt және docs/network.txt; hosted HTTPS требует настройки |
| F9 | JsonCache: запрос, время, последний список; stale только при fallback; встречи показывают ошибку и Retry |
| F10 | StatePanel исчерпывающе обрабатывает шесть типов; 401 → login, 404 → назад, 5xx со статусом, bad JSON → общее сообщение и debug log с полем |
| F11 | все экраны работают с фиксированными Fake-данными; в Fake нет запросов постеров |
| F12 | офлайн-набор в test/, widget-тест каждой feature, auth gate, join, debounce, гонки, формы |
| F13 | analyze/format/layer/structure и их фактические результаты; один класс в файле; State отделён через part |
| F14 | docs/decisions.md содержит 14 решений с альтернативой и ответственным |
| F15 | локальные APK/символы обеих версий; статус публикации подтверждается отдельно по GitHub Releases |
| F16 | своё имя, appId, icon и splash; отдельный локальный keystore; подписи и символы проверяются по версиям |
| F17 | физический телефон, mobile data и screenshot_about_release.png должен подтвердить участник; renderer не заменяет их |
| F18 | README, четыре реальных снимка renderer, команды, архитектура, команда, decisions; docs/demo-flow.mp4 — 120 s автоматизированной записи UI |

Открытые организационные условия: утверждение PROPOSAL.md; сроки промежуточной сдачи; GitHub-логин Бекарыса; реальные PR/review и не менее 35% коммитов у каждого. Изменение имён авторов, поддельные review и задние даты не используются. Последовательность Postman до Dart не подтверждена.

09.12.2026: UI/OMDb жаңартуынан кейін 82 тест passed; runner 31 s — F12 уақыт шегі расталмаған. Толық ашық тармақтар: docs/open-requirements.md.
