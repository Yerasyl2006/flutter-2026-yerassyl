# CampusScreen — Erasyl и Бекарыс

## Owners

План ответственности для изучения, review и защиты. GitHub-логин Бекарыса ожидается; имя или коммиты за него не создаются.

| Область | Owner | Reviewer |
| --- | --- | --- |
| lib/features/catalogue и его тесты | Erasyl | Бекарыс |
| lib/features/screenings и его тесты | Бекарыс | Erasyl |
| lib/features/profile и его тесты | Erasyl | Бекарыс |
| lib/core/api, ошибки, JSON | Erasyl | Бекарыс |
| lib/core/storage, Android release | Бекарыс | Erasyl |
| core/widgets, main, tool, env, CI | Erasyl | Бекарыс |
| docs, proposal, video, README | Бекарыс | Erasyl |

## Workflow

Основная ветка этого приложения: final/campus-screen (main учебного репозитория сохраняет практики). Рабочие ветки feature/<name> создаются от неё; base для взаимных PR — final/campus-screen; реальные PR, просмотренные другим участником, и минимум один содержательный комментарий с изменением по review. Каждый участник использует свой GitHub и свой email. Подготовленный с ИИ исходный код не заменяет личного изучения и участия в защите. Пока PR обоих участников не подтверждены, требование взаимных review остаётся открытым. Предложение PROPOSAL.md ещё не утверждено преподавателем.

Каталог: https://www.omdbapi.com — GET /?s=...&page=1 и /?i=tt...&plot=full, API-ключ в локальной конфигурации (не в Git). CRUD разработки: json-server 0.17.4, http://127.0.0.1:3002/screenings; эмулятор http://10.0.2.2:3002/screenings. На обычном телефоне этот адрес эмулятора не работает. Production HTTPS host хранится в env/prod.json и до настройки остаётся пустым.

## Contributions

Фактический git shortlog -sn добавляется из репозитория после коммитов и перед защитой. Требование минимум 35% у каждого не считается выполненным, пока история этого не показывает. Не добавляются вымышленные авторы, даты и review.

## Decisions

Подробные решения с альтернативами и ответственными: [docs/decisions.md](docs/decisions.md). Оба участника объясняют выбранные решения и минимум одно решение из области напарника.
