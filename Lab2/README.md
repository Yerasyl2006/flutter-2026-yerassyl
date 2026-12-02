# SaparGo

Lab 2 в репозитории [flutter-2026-yerassyl](https://github.com/Yerasyl2006/flutter-2026-yerassyl/tree/main/Lab2). GitHub Actions для этой папки: .github/workflows/lab2-check.yml в корне репозитория.

Планировщик путешествий на Flutter: каталог стран из countries.dev и собственные поездки с датами, бюджетом, заметками, статусом и рейтингом.

## Запуск

Chrome с настоящим публичным каталогом и локальным CRUD:
```powershell
cd C:\dev\Lab2
.\run-chrome.cmd
```
Скрипт запускает json-server и Flutter с env/web.json. Node.js и Flutter должны быть в PATH. Данные поездок остаются в backend/db.json, который исключён из Git.

Автономный режим защиты:
```powershell
flutter run -d chrome --web-port=7361 --dart-define=USE_FAKES=true --dart-define=ENV=defence
```
Или `powershell -ExecutionPolicy Bypass -File tool/run-web.ps1 -Fakes`.

Android с локальным сервером:
```powershell
# В одном терминале
powershell -ExecutionPolicy Bypass -File tool/start-backend.ps1
# В другом, после запуска эмулятора
flutter run --dart-define-from-file=env/local.json
```

Вход допускается fake по условию: корректная почта и пароль от 6 символов, например student@example.com / travel123. error123 демонстрирует отказ авторизации. UI не заполняет данные за пользователя. Учебная сессия хранится в flutter_secure_storage.

Для сборки с hosted CRUD заполните API_HOST и API_PATH в env/prod.json. API_HOST — только имя хоста, без https:// и пути. В production HTTP отключён; локальный HTTP разрешён только в debug.

## Семь экранов

Вход, каталог, сведения о стране, мои поездки, общая форма создания/редактирования, профиль/настройки, сведения о приложении. Оба списка показывают загрузку, ошибку с повтором, пустое состояние с действием и данные.

![Каталог](docs/screenshots/catalogue.png)
![Форма поездки](docs/screenshots/form.png)

Снимки получены Flutter renderer. Проверки физического телефона фиксируются отдельно.

## Архитектура в пяти строках

1. main.dart создаёт зависимости и выбирает Http/Fake репозитории.
2. core/api владеет HTTP, тайм-аутом, токеном, JSON и sealed исключениями.
3. features/catalogue, collection и profile содержат модели, данные, состояние и экраны.
4. ChangeNotifier не зависит от BuildContext; UI использует watch, read и select.
5. Постоянный кэш/фото на Android используют documents, настройки — shared_preferences, сессия — secure storage.

В файлах экранов Widget и State разделены через part: это одна Dart-библиотека с сохранённой приватностью и одним классом в каждом файле. test/ повторяет размещение проверяемых классов в lib/.

## Команда

| Область | Owner | Reviewer |
| --- | --- | --- |
| Каталог и core/api | Erasyl | Самопроверка |
| Коллекция и core/storage | Erasyl | Самопроверка |
| Профиль, UI, tests, release | Erasyl | Самопроверка |

Работа выполняется индивидуально. Условия парных review и долей коммитов требуют отдельного решения преподавателя; второй участник и его действия не выдумываются. Полный договор — TEAM.md.

## Проверки

```powershell
powershell -ExecutionPolicy Bypass -File tool/check.ps1
```

Набор содержит 63 офлайн-теста: JSON и имена ошибочных полей, HTTP-статусы/timeout, кэш, старые запросы, повторные нажатия, CRUD, сортировка/фильтр, сессия, форма и оба списка с Retry.

Фактические результаты последнего прогона хранятся в docs/tests.txt, docs/analysis.txt и docs/format.txt. Последний прогон: 63/63, runner 8 с, полная команда 15,24 с; analyze — 0 issues; format — 73 файла, 0 изменений. Строгий лимит полной команды <10 с на этой машине не подтверждён.

## Проверка настоящих API

```powershell
# При работающем tool/start-backend.ps1
flutter test --no-pub tool/network_smoke_test.dart
```
Этот отдельный прогон требует интернет и локальный сервер; обычный test/ остаётся офлайн. Он проверяет публичный каталог, серверный поиск, создание/чтение/изменение/удаление поездки и 404 после удаления. Запись проверки удаляется, существующие поездки сохраняются.

Postman-коллекция: docs/Tripfolio.postman_collection.json. Порядок: Catalogue search → List trips → Create trip → Get trip → Update trip → Delete trip. Создание автоматически сохраняет tripId для следующих запросов. Настоящие снимки Postman с ответами 200/201 сохранены в docs/evidence/; проверенная тестовая поездка удалена. Снимки «до написания Dart» нельзя получить задним числом.

## Decisions

1. Каталог и личные поездки — разные ресурсы с отдельными репозиториями. — Erasyl.
2. countries.dev используется для вложенных данных стран и серверного поиска; выбор API нужно согласовать. — Erasyl.
3. json-server выбран как разрешённый заданием mock для CRUD без самостоятельного backend. — Erasyl.
4. Адреса передаются через Env, чтобы менять окружение без редактирования исходников. — Erasyl.
5. Fake-репозитории дают воспроизводимый запуск без сети на защите. — Erasyl.
6. ApiClient добавляет токен, а публичному каталогу его не отправляет. — Erasyl.
7. JSON читается через типизированные проверки с именем ресурса и поля. — Erasyl.
8. Кэш учитывает поисковый запрос, а stale сбрасывается перед новой загрузкой. — Erasyl.
9. Сортировка работает с копией списка, не изменяя порядок репозитория. — Erasyl.
10. Фото на Android переносится из временного пути камеры в documents; web сохраняет выбранное изображение в браузере. — Erasyl.

## Сборка и ключ

```powershell
powershell -ExecutionPolicy Bypass -File tool/build-release.ps1
# После настройки hosted-сервера
powershell -ExecutionPolicy Bypass -File tool/build-release.ps1 -Production
```

Keystore и key.properties находятся только локально и исключены из Git. Сертификат и результат apksigner находятся в docs/. APK и архив символов — в release/, они прикладываются к GitHub Releases отдельно. Сборка с Fake-репозиториями помечается offline, production — только после настройки HTTPS-сервера.

## Pre-release checklist

- [x] Исходники и pubspec.lock зафиксированы локально; секреты исключены.
- [x] Публичный каталог и реальный HTTP CRUD проверены; доказательства приложены.
- [x] flutter analyze выдаёт 0 issues.
- [x] dart format показывает 0 changed.
- [ ] Офлайн-тесты прошли; время на машине защиты проверено.
- [ ] USE_FAKES=true проверен без сети.
- [x] Кэш, отсутствие кэша, Retry и stale проверены офлайн-тестами.
- [ ] Сессия, тема, фильтр и фото переживают kill/reopen.
- [ ] Камера проверена: отказ, постоянный отказ, настройки, отмена.
- [ ] Имя, adaptive icon, Android 12 splash, About и разрешения проверены.
- [x] Актуальный подписанный offline APK собран с release/split-per-abi/obfuscate.
- [x] Символы архивированы по версии; подпись APK проверена.
- [ ] Production APK установлен из файла на реальный телефон и проверен через мобильный интернет.
- [ ] Опубликованы два настоящих GitHub Releases с APK; CHANGELOG им соответствует.

Фактически закрытые пункты отмечаются после проверки. Согласование одиночной сдачи и API хранится отдельно; наличие работающей программы не заменяет индивидуальную защиту.




