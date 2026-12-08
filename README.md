# CampusScreen

Студенческий киноклуб выбирает сериал и планирует совместный просмотр: время, место, участники и общий бюджет.

Исходники финала размещаются в отдельной ветке `final/campus-screen` учебного репозитория; ветка main с практиками и Lab2 не изменяется.

```powershell
git clone --branch final/campus-screen https://github.com/Yerasyl2006/flutter-2026-yerassyl.git CampusScreen
cd CampusScreen
flutter pub get
```

## Запуск

Chrome без сети:

```powershell
cd C:\dev\FinalProject
.\run-demo.cmd
```

Chrome с настоящим каталогом TVMaze и локальным CRUD:

```powershell
.\run-chrome.cmd
```

Скрипт запускает json-server на 127.0.0.1:3002. Для Android-эмулятора: запустите `tool/start-backend.ps1`, затем `flutter run --dart-define-from-file=env/local.json`. Самостоятельный офлайн-запуск: `flutter run -d chrome --dart-define=USE_FAKES=true`.

Вход учебный, как разрешено заданием: корректная почта и пароль от 6 символов. Для демонстрации отказа — пароль error123. Пароль не сохраняется. Настоящая серверная регистрация и воспроизведение видео в объём проекта не входят.

## Восемь экранов

Вход → каталог → сведения о сериале → форма встречи → список встреч → программа встречи → профиль → About. Переход к форме создания начинается с выбора сериала; пустая коллекция предлагает правильное действие.

![Каталог](docs/screenshots/catalogue.png)
![Программа встречи](docs/screenshots/program.png)
![Форма](docs/screenshots/form.png)
![Клуб](docs/screenshots/profile.png)

[Двухминутная запись основного пути](docs/demo-flow.mp4). Снимки и видео получены автоматизированным проходом реального UI через Flutter renderer; они не заменяют доказательства настоящего телефона.

## Архитектура в пяти строках

1. main.dart создаёт зависимости и выбирает Http/Fake.
2. core/api владеет HTTP, timeout, JSON, токеном и sealed ошибками.
3. Каждая feature содержит свои models, repository, ChangeNotifier, screens и tests.
4. ScreeningProgram объединяет каталог и встречи в модели; UI только отображает результат.
5. Общие состояния и Provider обновляют интерфейс; постоянные данные сохраняются в подходящих хранилищах.

## Проверки

```powershell
powershell -ExecutionPolicy Bypass -File tool/check.ps1
```

64 офлайн-теста: модели, HTTP mappings, debounce, кэш, гонки запросов, CRUD, join, сохранение, auth gate и widget-тесты трёх функций. Подтверждённый прогон: runner 9 s, полная команда 14.94 s. analyze: No issues found. Сырые результаты: docs/tests.txt, docs/test-duration.txt, docs/analysis.txt.

Реальные запросы проверяются отдельно: docs/network.txt. Обычный test/ не использует сеть.

## Команда и решения

| Owner | Область | Reviewer |
| --- | --- | --- |
| Erasyl | catalogue, profile, core/api | Бекарыс |
| Бекарыс | screenings, core/storage, release | Erasyl |

Это план ответственности; фактические коммиты и review проверяются отдельно. [TEAM.md](TEAM.md), [предложение](PROPOSAL.md), [решения с альтернативами](docs/decisions.md).

## Сборка

```powershell
powershell -ExecutionPolicy Bypass -File tool/build-release.ps1
# После настройки HTTPS CRUD:
powershell -ExecutionPolicy Bypass -File tool/build-release.ps1 -Production
```

Application ID: kz.erasyl.campusscreen. Только Android release проверяется сборкой; web предназначен для разработки и демонстрации. Production API_HOST пока требует фактического HTTPS endpoint. Ключ подписи и key.properties исключены из Git; APK и символы прикладываются к Releases отдельно. История версии — CHANGELOG.md.

## Четырнадцать проверок перед выпуском

- [x] Исходники, lock-файл и проверка слоёв committed; секретов в истории нет.
- [x] Публичный каталог и CRUD проверены настоящими запросами.
- [x] flutter analyze: 0 issues.
- [x] Форматирование и структура проверены.
- [x] Офлайн-тесты прошли; время приведено выше.
- [x] Fake-репозитории и auth gate проверены без сети.
- [x] Кэш, отсутствие кэша, stale, Retry и ошибки проверены тестами.
- [ ] Токен, настройки и фото проверены kill/reopen на телефоне.
- [ ] Отказ камеры, постоянный отказ, переход в настройки и отмена проверены на телефоне.
- [ ] Имя, icon, splash, About и разрешения проверены на устройстве.
- [x] Подписанный arm64 APK с obfuscation собран и проверен.
- [x] Символы каждой версии архивированы, подпись проверена.
- [ ] Release установлен из APK на настоящий телефон и проверен через мобильную сеть; docs/screenshot_about_release.png получен на нём.
- [x] v1.0.0 и v1.1.0 опубликованы в GitHub Releases с APK; CHANGELOG соответствует им.

Утверждение PROPOSAL, сроки промежуточной сдачи и настоящая история участия обоих студентов не подменяются работающим приложением.

Релизы: [v1.0.0](https://github.com/Yerasyl2006/flutter-2026-yerassyl/releases/tag/v1.0.0), [v1.1.0](https://github.com/Yerasyl2006/flutter-2026-yerassyl/releases/tag/v1.1.0). GitHub Actions: проверки и публикация завершены успешно.
