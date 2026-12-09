part of 'screenings_screen.dart';

class _ScreeningsScreenState extends State<ScreeningsScreen> {
  bool _dialog = false;
  Future<void> _remove(Screening item) async {
    if (_dialog || context.read<ScreeningsNotifier>().busy) return;
    _dialog = true;
    try {
      final confirmed = await confirmAction(
        context,
        'Удалить встречу?',
        item.showTitle,
      );
      if (!confirmed || !mounted) return;
      final state = context.read<ScreeningsNotifier>();
      final ok = await state.remove(item.id);
      if (!ok && mounted) {
        showFailure(
          context,
          state.error == null
              ? 'Не удалось удалить'
              : messageFor(state.error as ApiException),
        );
      }
    } finally {
      _dialog = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ScreeningsNotifier>();
    final emptyFiltered = state.state == LoadState.data && state.items.isEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Встречи клуба')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: state.busy ? null : widget.chooseShow,
        icon: const Icon(Icons.add),
        label: const Text('Выбрать фильм'),
      ),
      body: Column(
        children: [
          _filter(state),
          Expanded(
            child: StatePanel(
              state: emptyFiltered ? LoadState.empty : state.state,
              error: state.error,
              retry: () {
                if (emptyFiltered) {
                  context.read<ScreeningsNotifier>().setFilter('all');
                } else if (state.state == LoadState.empty) {
                  widget.chooseShow();
                } else {
                  context.read<ScreeningsNotifier>().load();
                }
              },
              empty:
                  emptyFiltered
                      ? 'В этом статусе встреч нет'
                      : 'Запланируйте первый просмотр вместе с клубом',
              action: emptyFiltered ? 'Показать все' : 'Выбрать фильм',
              child: _list(state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filter(ScreeningsNotifier state) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
    child: Row(
      children: [
        for (final entry
            in const {
              'all': 'Все встречи',
              'planned': 'В планах',
              'completed': 'Завершены',
              'cancelled': 'Отменены',
            }.entries)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: state.filter == entry.key,
              showCheckmark: false,
              side: BorderSide.none,
              onSelected:
                  (_) =>
                      context.read<ScreeningsNotifier>().setFilter(entry.key),
            ),
          ),
      ],
    ),
  );
  Widget _list(ScreeningsNotifier state) => LayoutBuilder(
    builder: (context, size) {
      final wide = size.maxWidth >= 600;
      final items = state.items;
      return RefreshIndicator(
        onRefresh:
            () =>
                state.busy
                    ? Future.value()
                    : context.read<ScreeningsNotifier>().load(),
        child: ListView.separated(
          key: const Key('screenings-scroll'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          itemCount: 1 + (wide ? (items.length + 1) ~/ 2 : items.length),
          separatorBuilder: (_, i) => const SizedBox(height: 12),
          itemBuilder: (_, position) {
            if (position == 0) return ScreeningsOverview(state: state);
            final i = position - 1;
            if (!wide) return _card(items[i], state);
            final index = i * 2;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _card(items[index], state)),
                  const SizedBox(width: 12),
                  Expanded(
                    child:
                        index + 1 < items.length
                            ? _card(items[index + 1], state)
                            : const SizedBox.shrink(),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
  Widget _card(Screening item, ScreeningsNotifier state) => Card(
    key: Key('meeting-${item.id}'),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap:
          state.busy
              ? null
              : () => Navigator.pushNamed(
                context,
                Routes.screening,
                arguments: item.id,
              ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.showTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            _detail(Icons.schedule_outlined, dateLabel(item.startsAt)),
            const SizedBox(height: 8),
            _detail(Icons.place_outlined, item.venue),
            const SizedBox(height: 8),
            _detail(
              Icons.people_outline,
              '${item.seats} чел. · ${item.costPerPerson.toStringAsFixed(0)} ₸ / чел.',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(label: Text(item.statusLabel)),
                if (state.deleting == item.id)
                  const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    tooltip: 'Удалить встречу',
                    onPressed: state.busy ? null : () => _remove(item),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  Widget _detail(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Icon(
          icon,
          size: 18,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}
