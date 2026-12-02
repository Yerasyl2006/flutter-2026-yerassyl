part of 'collection_screen.dart';

class _CollectionScreenState extends State<CollectionScreen> {
  bool _confirming = false;
  Future<void> _form(BuildContext context, [Trip? trip]) async {
    final saved = await Navigator.pushNamed(
      context,
      Routes.form,
      arguments: trip,
    );
    if (saved is Trip && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Поездка сохранена')));
    }
  }

  Future<void> _delete(BuildContext context, Trip trip) async {
    if (_confirming || context.read<TripsNotifier>().busy) return;
    _confirming = true;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder:
            (c) => AlertDialog(
              title: const Text('Удалить поездку?'),
              content: Text(trip.countryName),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Отмена'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('Удалить'),
                ),
              ],
            ),
      );
      if (confirmed != true || !context.mounted) return;
      final state = context.read<TripsNotifier>();
      final ok = await state.delete(trip.id);
      if (!ok && context.mounted && state.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorText(state.error!))));
      }
    } finally {
      _confirming = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TripsNotifier>();
    return _screen(context, state);
  }

  Widget _screen(BuildContext context, TripsNotifier state) {
    final items = state.items;
    return Scaffold(
      appBar: AppBar(title: const Text('Мои поездки')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: state.busy ? null : () => _form(context),
        icon: const Icon(Icons.add),
        label: const Text('Новая поездка'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: DropdownButtonFormField<String>(
              value: state.filter,
              decoration: const InputDecoration(labelText: 'Статус'),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('Все поездки')),
                DropdownMenuItem(value: 'planned', child: Text('В планах')),
                DropdownMenuItem(value: 'booked', child: Text('Забронированы')),
                DropdownMenuItem(value: 'visited', child: Text('Завершены')),
              ],
              onChanged: (v) {
                if (v != null) context.read<TripsNotifier>().setFilter(v);
              },
            ),
          ),
          Expanded(
            child: StateView(
              state:
                  state.state == LoadState.data && items.isEmpty
                      ? LoadState.empty
                      : state.state,
              error: state.error,
              retry: () {
                if (items.isEmpty && state.state != LoadState.error) {
                  _form(context);
                } else {
                  context.read<TripsNotifier>().load();
                }
              },
              emptyText: 'Поездок нет.',
              emptyAction: 'Добавить поездку',
              child: RefreshIndicator(
                onRefresh: () async {
                  final notifier = context.read<TripsNotifier>();
                  if (!notifier.busy) await notifier.load();
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder:
                      (_, i) => _card(
                        context,
                        items[i],
                        state.busy,
                        state.deletingId,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(
    BuildContext context,
    Trip trip,
    bool busy,
    String? deletingId,
  ) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.all(16),
      isThreeLine: true,
      onTap: busy ? null : () => _form(context, trip),
      leading: const CircleAvatar(child: Icon(Icons.flight_takeoff)),
      title: Text(trip.countryName),
      subtitle: Text(
        '${trip.startDate.toIso8601String().substring(0, 10)} · ${trip.durationDays} дн.\n${trip.statusLabel} · ${trip.budget.toStringAsFixed(0)} ₸',
      ),
      trailing:
          deletingId == trip.id
              ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
              : IconButton(
                tooltip: 'Удалить',
                onPressed: busy ? null : () => _delete(context, trip),
                icon: const Icon(Icons.delete_outline),
              ),
    ),
  );
}
