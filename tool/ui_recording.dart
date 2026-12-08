import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

class UiRecording {
  UiRecording(this.tester, this.key);
  final WidgetTester tester;
  final GlobalKey key;
  int frames = 0;
  Future<void> hold(int seconds) async {
    for (var i = 0; i < seconds * 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final picture = await boundary.toImage(pixelRatio: 1);
        final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
        if (bytes == null) throw StateError('Frame encoding failed');
        final file = File(
          'build/video/frame-${frames.toString().padLeft(5, '0')}.png',
        );
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes.buffer.asUint8List());
        picture.dispose();
      });
      frames++;
    }
  }

  Future<void> snapshot(String name) async {
    await tester.runAsync(() async {
      final source = File(
        'build/video/frame-${(frames - 1).toString().padLeft(5, '0')}.png',
      );
      final target = File('docs/screenshots/$name.png');
      await target.parent.create(recursive: true);
      await source.copy(target.path);
    });
  }
}
