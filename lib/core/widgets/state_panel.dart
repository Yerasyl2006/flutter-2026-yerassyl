import 'package:flutter/material.dart';
import '../api/api_exception.dart';
import '../state/load_state.dart';

String messageFor(ApiException error) => switch (error) {
  NoConnectionException() => 'Нет связи. Проверьте подключение и повторите.',
  UnauthorizedException() => 'Сессия завершена. Войдите снова.',
  NotFoundException() => 'Запись больше недоступна. Вернитесь назад.',
  ValidationException() => error.message,
  ServerException(:final status) =>
    'Сервер недоступен ($status). Повторите позже.',
  BadResponseException() => 'Не удалось прочитать ответ сервера. Повторите.',
};

class StatePanel extends StatelessWidget {
  const StatePanel({
    super.key,
    required this.state,
    required this.child,
    required this.retry,
    this.error,
    this.empty = 'Пока ничего нет',
    this.action = 'Обновить',
    this.onGone,
  });
  final LoadState state;
  final Widget child;
  final VoidCallback retry;
  final VoidCallback? onGone;
  final ApiException? error;
  final String empty, action;
  @override
  Widget build(BuildContext context) => switch (state) {
    LoadState.loading => const Center(child: CircularProgressIndicator()),
    LoadState.data => child,
    LoadState.empty => _notice(
      context,
      Icons.local_activity_outlined,
      empty,
      action,
      retry,
    ),
    LoadState.error => _notice(
      context,
      Icons.cloud_off_outlined,
      error == null
          ? 'Не удалось загрузить'
          : messageFor(error as ApiException),
      error is NotFoundException && onGone != null ? 'Назад' : 'Повторить',
      error is NotFoundException ? onGone ?? retry : retry,
    ),
  };
  Widget _notice(
    BuildContext context,
    IconData icon,
    String text,
    String button,
    VoidCallback action,
  ) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: action, child: Text(button)),
        ],
      ),
    ),
  );
}
