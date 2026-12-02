import 'package:flutter/material.dart';
import '../api/api_exception.dart';
import '../state/load_state.dart';

class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.state,
    required this.retry,
    required this.child,
    this.error,
    this.emptyText = 'Пока ничего нет. Добавьте первую запись.',
    this.emptyAction = 'Обновить',
  });
  final LoadState state;
  final ApiException? error;
  final VoidCallback retry;
  final Widget child;
  final String emptyText, emptyAction;
  @override
  Widget build(BuildContext context) => switch (state) {
    LoadState.loading => const Center(child: CircularProgressIndicator()),
    LoadState.error => _message(
      Icons.cloud_off_rounded,
      error == null ? 'Не удалось загрузить данные.' : errorText(error!),
      'Повторить',
      retry,
    ),
    LoadState.empty => _message(
      Icons.explore_outlined,
      emptyText,
      emptyAction,
      retry,
    ),
    LoadState.data => child,
  };
  Widget _message(
    IconData icon,
    String text,
    String label,
    VoidCallback action,
  ) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56),
          const SizedBox(height: 18),
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          FilledButton(onPressed: action, child: Text(label)),
        ],
      ),
    ),
  );
}

String errorText(ApiException error) => switch (error) {
  NoConnectionException() => error.message,
  UnauthorizedException() => error.message,
  NotFoundException() => error.message,
  ValidationException() => error.message,
  ServerException(:final status) =>
    'Ошибка сервера ($status). Попробуйте позже.',
  BadResponseException() => error.message,
};
