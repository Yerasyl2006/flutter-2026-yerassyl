import 'package:flutter/material.dart';

String dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
String cacheAge(DateTime? saved, {DateTime? now}) {
  if (saved == null) return 'время неизвестно';
  final minutes = (now ?? DateTime.now()).difference(saved).inMinutes;
  if (minutes < 1) return 'только что';
  if (minutes < 60) return '$minutes мин. назад';
  if (minutes < 1440) return '${minutes ~/ 60} ч. назад';
  return '${minutes ~/ 1440} дн. назад';
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String body,
) async =>
    await showDialog<bool>(
      context: context,
      builder:
          (c) => AlertDialog(
            title: Text(title),
            content: Text(body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Отмена'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Подтвердить'),
              ),
            ],
          ),
    ) ??
    false;
void showFailure(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));
