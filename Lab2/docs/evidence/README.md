# Postman: фактическая проверка 2026-12-02

Коллекция SaparGo Lab2 импортирована в Postman пользователя. Выполнены настоящие запросы:

- Catalogue search: GET https://countries.dev/name/kazakhstan → 200 OK, JSON Kazakhstan и вложенные flags.
- Create trip: POST http://127.0.0.1:3000/trips → 201 Created; тест Postman прошёл, tripId сохранён автоматически.
- Get trip: GET /trips/1 → 200 OK.
- Update trip: PUT /trips/1 → 200 OK; бюджет 600000, статус booked, рейтинг 4.
- Delete trip: DELETE /trips/1 → 200 OK.
- List trips: GET /trips → 200 OK, [] после удаления созданной тестовой записи.

PNG рядом — настоящие снимки окна Postman без изменения содержимого. baseUrl в коллекции равен http://127.0.0.1:3000. Это локальный HTTP mock, не hosted HTTPS production.

Проверка проведена после реализации Dart. Требование снимков до написания кода задним числом не подтверждается.
