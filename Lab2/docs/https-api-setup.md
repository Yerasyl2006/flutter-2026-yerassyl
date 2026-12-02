# HTTPS MockAPI schema

Ресурс: trips. Начальное число записей: 0.
Служебный id оставляется Object ID; остальные поля:

| Поле | Тип |
| --- | --- |
| countryCode | String |
| countryName | String |
| startDate | String (ISO 8601 из приложения) |
| endDate | String (ISO 8601 из приложения) |
| budget | Number |
| notes | String |
| status | String |
| rating | Number |

Приложение отправляет все поля при создании и изменении. Случайно
сгенерированные записи не нужны: они могут не пройти проверку ISO-дат.

После создания сервиса его фактический HTTPS URL ресурса trips передаётся
в tool/configure-production.ps1 -TripsUrl. Скрипт настраивает env/prod.json
и baseUrl Postman. Затем выполняется реальный round trip:

flutter test --no-pub tool/network_smoke_test.dart --dart-define-from-file=env/prod.json

Тест создаёт собственную запись, проверяет чтение/изменение/удаление и 404.
При отсутствии ошибок существующие поездки остаются на сервере.

Эта инструкция не подтверждает создание или публикацию сервиса.
