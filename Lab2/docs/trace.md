# Разбор намеренной ошибки

Команда: dart tool/crash_example.dart. Неверная дата передаётся только в демонстрационном скрипте.
Полный фактический вывод сохранён в trace-raw.txt.

Сообщение: FormatException: Trip.startDate: неверная дата ISO 8601.
Первый собственный frame: #0 JsonFields.date, lib/core/json_fields.dart:24:7.
Следующий frame: #1 new Trip.fromJson, lib/features/collection/models/trip.dart:33:27.
Вызывающий код: #2 main, tool/crash_example.dart:4:8.

Путь: входной JSON → Trip.fromJson → JsonFields.date → DateTime.parse → FormatException с именем поля.
HttpTripRepository преобразует ошибку формата в BadResponseException; тест проверяет наличие Trip.startDate в сообщении.
