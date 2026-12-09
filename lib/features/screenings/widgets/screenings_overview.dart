import 'package:flutter/material.dart';
import '../../../core/routes.dart';
import '../../../core/widgets/club_hero.dart';
import '../../../core/widgets/formatters.dart';
import '../state/screenings_notifier.dart';

class ScreeningsOverview extends StatelessWidget {
  const ScreeningsOverview({super.key, required this.state});
  final ScreeningsNotifier state;
  @override
  Widget build(BuildContext context) {
    final next = state.nextUpcoming(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (next != null)
          ClubHero(
            label: 'БЛИЖАЙШИЙ ПРОСМОТР',
            title: 'Смотрим ${next.showTitle}',
            subtitle: '${dateLabel(next.startsAt)} · ${next.venue}',
            action: FilledButton.tonalIcon(
              onPressed:
                  state.busy
                      ? null
                      : () => Navigator.pushNamed(
                        context,
                        Routes.screening,
                        arguments: next.id,
                      ),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Программа встречи'),
            ),
          ),
        if (next != null) const SizedBox(height: 16),
        _stats(context),
        const SizedBox(height: 24),
        Text('Расписание клуба', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Время, место и компания — всё в одном месте.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _stats(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      _stat(
        context,
        Icons.event_outlined,
        '${state.plannedCount}',
        'Запланировано',
      ),
      _stat(
        context,
        Icons.check_circle_outline,
        '${state.completedCount}',
        'Завершено',
      ),
      _stat(
        context,
        Icons.account_balance_wallet_outlined,
        '${state.plannedBudget.toStringAsFixed(0)} ₸',
        'Бюджет планов',
      ),
    ],
  );

  Widget _stat(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 110),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: .5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: scheme.primary, size: 20),
          const SizedBox(height: 12),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
