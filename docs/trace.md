# Исправление ошибки обновления программы

Ошибка воспроизведена в базовой версии v1.0.0 после редактирования встречи:
`setState() callback argument returned a Future.`

Первый собственный frame фактического trace: `_ScreeningDetailScreenState._reload`,
`lib/features/screenings/screens/screening_detail_screen_state.dart:11:21` в v1.0.0.
Путь: возврат из формы → _edit → _reload → выражение присваивания Future внутри setState.

В v1.1.0 Future создаётся до setState, а синхронный callback только присваивает поле.
Регрессионный widget-тест сначала воспроизвёл ошибку: build/regression-red.txt.
Проверенный тест: test/features/screenings/screens/screening_detail_screen_test.dart.
