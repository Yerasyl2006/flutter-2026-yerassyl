# Как защищать CampusScreen

Основной путь: войти → найти Sherlock → открыть сведения → создать встречу → открыть программу → изменить бюджет → отфильтровать → подтвердить удаление → изменить тему → показать About.

Erasyl объясняет main, ApiClient, CatalogueNotifier, debounce, JSON и auth gate. Бекарыс объясняет Screening, CRUD, ScreeningProgram.join, форменные проверки, кэш и release. Каждый читает модуль напарника и задаёт ему вопросы до защиты.

Путь сохранения: Form.validate → ScreeningsNotifier.save → repository.create/update → ApiClient → JSON → Screening.fromJson → reload → notifyListeners → UI.

Практика: добавить nullable-поле и два теста; новый HTTP статус и исчерпывающий switch; новый getter с select; зависимый валидатор; другое действие empty state; возраст кэша; сортировка копии списка; тест 503 + Retry; bump и release.

Не выдавать fake token за серверный JWT, локальный mock за production HTTPS, renderer за телефон, локальный тег за опубликованный релиз или план владельцев за историю совместной разработки.
