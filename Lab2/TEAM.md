# SaparGo — индивидуальное выполнение Lab 2

## Owners

| Папка или область | Owner | Reviewer |
| --- | --- | --- |
| lib/features/catalogue | Erasyl | Самопроверка |
| lib/features/collection | Erasyl | Самопроверка |
| lib/features/profile | Erasyl | Самопроверка |
| lib/core/api и core/json_fields.dart | Erasyl | Самопроверка |
| lib/core/storage | Erasyl | Самопроверка |
| lib/core/widgets, core/state, env, routes, main.dart | Erasyl | Самопроверка |
| test/, tool/, docs/ | Erasyl | Самопроверка |
| Android, iOS, web, release | Erasyl | Самопроверка |

Сдачу одному и замену API нужно подтвердить у преподавателя. Указание владельца означает, что он изучает и защищает решения. Часть кода подготовлена с помощью ИИ; документ не утверждает, что владелец написал её без помощи.

## Workflow

Рабочие ветки feature/<name>, реальные коммиты и PR при наличии доступа к GitHub. Единственный участник проводит самопроверку. Второй reviewer не указан вымышленно; исходное правило взаимных review требует согласования индивидуального формата. История создаётся фактическими изменениями без поддельных дат и авторов.

## Contributions

Вывод git shortlog -sn добавляется из действительного репозитория перед защитой. Для одного участника требование двух авторов с долями минимум 35% автоматически невыполнимо; решение о его применении принимает преподаватель.

## Decisions

- Каталог: countries.dev, HTTPS GET /countries и /name/{name}; согласовать выбранный API. — Erasyl.
- Коллекция разработки: json-server; компьютер/Chrome http://127.0.0.1:3000/trips, Android-эмулятор http://10.0.2.2:3000/trips. — Erasyl.
- Hosted production CRUD задаётся отдельно в env/prod.json; адрес ещё ожидается от владельца аккаунта. — Erasyl.
- Поля Trip: id, countryCode, countryName, startDate, endDate, budget, notes, status, rating. — Erasyl.
- Feature state получает интерфейс репозитория через конструктор; HTTP принадлежит ApiClient. — Erasyl.
- Sealed API-ошибки и State разделены на part-файлы ради одного класса на файл. — Erasyl.
- Повторные запросы объединяются или блокируются, старые ответы не заменяют новые. — Erasyl.
- На защите используется USE_FAKES=true; реальный вход не требуется условием. — Erasyl.
