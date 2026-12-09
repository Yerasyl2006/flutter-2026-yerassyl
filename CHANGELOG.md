# Changelog

## Unreleased — UI and OMDb

- Softer blue/violet theme, branded catalogue and login, poster fallbacks, floating navigation and clearer cards.
- Meetings overview: nearest future planned screening, planned/completed counts, planned budget, status chips and per-person costs.
- OMDb search and lazy full-detail loading, nested IMDb rating, nullable N/A handling, quota/configuration/not-found errors and provider-specific cache keys.
- Local API-key config is ignored by Git; Postman collection contains a blank variable for it.
- New model, repository, overview and detail tests. Existing published APKs are unchanged.


## 1.1.0

Исправлены async setState при возврате из формы, высота адаптивных карточек при крупном шрифте и обработка повреждённых настроек. Добавлены регрессионные тесты, четыре снимка и запись UI на 120 секунд. Версия повышена до 1.1.0+2. Публикация считается выполненной только после проверки GitHub Releases.

## 1.0.0

Первый CampusScreen: новый каталог сериалов, восемь экранов, CRUD встреч, join двух ресурсов, серверный поиск с debounce, профиль, учебная сессия, offline cache и 61 тест. Локальная подготовка выпуска не считается публикацией GitHub Release.
