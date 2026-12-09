import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/features/catalogue/screens/show_detail_loader.dart';
import 'package:campus_screen/features/catalogue/models/show_item.dart';
import '../../../fixtures.dart';

void main() {
  testWidgets('Detail 503 Retry loads complete metadata', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ShowDetailLoader(
          id: 1,
          load: (_) async {
            if (calls++ == 0) throw const ServerException(503);
            return ShowItem.fromOmdb(omdbMovie);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('503'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text(omdbMovie['Title'] as String), findsOneWidget);
    expect(find.text(omdbMovie['Plot'] as String), findsOneWidget);
  });
  testWidgets('Leaving pending detail ignores its late completion', (
    tester,
  ) async {
    final completer = Completer<ShowItem>();
    await tester.pumpWidget(
      MaterialApp(home: ShowDetailLoader(id: 1, load: (_) => completer.future)),
    );
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    completer.complete(sampleShow);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
