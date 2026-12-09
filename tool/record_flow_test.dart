import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../test/widget_support.dart';
import 'ui_recording.dart';

void main() {
  testWidgets(
    'Record the actual offline interface flow and four screenshots',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final font = File('C:/Windows/Fonts/arial.ttf');
      if (font.existsSync()) {
        final loader = FontLoader('Roboto')
          ..addFont(Future.value(ByteData.sublistView(font.readAsBytesSync())));
        await loader.load();
      }
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
      final boundary = GlobalKey();
      final state = await pumpCampus(
        tester,
        signedIn: false,
        captureKey: boundary,
      );
      final record = UiRecording(tester, boundary);
      await record.hold(4);
      await tester.enterText(
        find.byKey(const Key('email')),
        'student@example.com',
      );
      await record.hold(3);
      await tester.enterText(find.byKey(const Key('password')), 'screen123');
      await record.hold(3);
      tester.testTextInput.hide();
      await tester.ensureVisible(find.text('Войти в клуб'));
      await tester.tap(find.text('Войти в клуб'));
      await record.hold(5);
      await record.snapshot('catalogue');
      await tester.tap(find.text('Under the Dome'));
      await record.hold(7);
      await tester.ensureVisible(find.text('Запланировать встречу'));
      await tester.tap(find.text('Запланировать встречу'));
      await record.hold(4);
      await tester.enterText(find.byKey(const Key('venue')), 'Кампус · зал 2');
      await record.hold(3);
      await tester.enterText(find.byKey(const Key('seats')), '8');
      await record.hold(3);
      await tester.enterText(find.byKey(const Key('budget')), '12000');
      await record.hold(3);
      await tester.enterText(
        find.byKey(const Key('notes')),
        'После просмотра обсуждаем героев и сюжет.',
      );
      tester.testTextInput.hide();
      await record.hold(4);
      await record.snapshot('form');
      await tester.ensureVisible(find.text('Сохранить встречу'));
      await record.hold(2);
      await tester.tap(find.text('Сохранить встречу'));
      await record.hold(4);
      expect(state.screenings.count, 1);
      await tester.tap(find.byTooltip('Назад'));
      await record.hold(2);
      await tester.tap(find.text('Встречи'));
      await record.hold(5);
      await record.snapshot('meetings');
      await tester.scrollUntilVisible(
        find.text('Under the Dome'),
        250,
        scrollable: find.descendant(
          of: find.byKey(const Key('screenings-scroll')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Under the Dome'));
      await record.hold(7);
      await record.snapshot('program');
      await tester.ensureVisible(find.text('Изменить встречу'));
      await tester.tap(find.text('Изменить встречу'));
      await record.hold(3);
      await tester.enterText(find.byKey(const Key('budget')), '16000');
      await record.hold(3);
      tester.testTextInput.hide();
      await tester.ensureVisible(find.text('Сохранить встречу'));
      await tester.tap(find.text('Сохранить встречу'));
      await record.hold(5);
      await tester.tap(find.byTooltip('Назад'));
      await record.hold(2);
      await tester.tap(find.text('Мой клуб'));
      await record.hold(4);
      await tester.enterText(find.byKey(const Key('club-name')), 'Campus Club');
      tester.testTextInput.hide();
      await tester.ensureVisible(find.text('Сохранить название'));
      await tester.tap(find.text('Сохранить название'));
      await record.hold(4);
      await tester.ensureVisible(find.byType(Switch));
      await tester.tap(find.byType(Switch));
      await record.hold(5);
      await record.snapshot('profile');
      await tester.ensureVisible(find.text('О приложении'));
      await tester.tap(find.text('О приложении'));
      await record.hold(5);
      await tester.tap(find.byTooltip('Назад'));
      await record.hold(2);
      await tester.ensureVisible(find.text('Выйти из аккаунта'));
      await tester.tap(find.text('Выйти из аккаунта'));
      await record.hold(3);
      await tester.tap(find.text('Подтвердить'));
      await record.hold(4);
      while (record.frames < 600) {
        await record.hold(1);
      }
      expect(record.frames, 600);
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
