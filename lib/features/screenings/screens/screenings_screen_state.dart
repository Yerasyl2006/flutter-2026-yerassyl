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
        label: const Text('Выбрать сериал'),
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
              action: emptyFiltered ? 'Показать все' : 'Выбрать сериал',
              child: _list(state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filter(ScreeningsNotifier state) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
    child: DropdownButtonFormField<String>(
      value: state.filter,
      decoration: const InputDecoration(labelText: 'Статус'),
      items: const [
        DropdownMenuItem(value: 'all', child: Text('Все встречи')),
        DropdownMenuItem(value: 'planned', child: Text('Запланированные')),
        DropdownMenuItem(value: 'completed', child: Text('Завершённые')),
        DropdownMenuItem(value: 'cancelled', child: Text('Отменённые')),
      ],
      onChanged: (value) {
        if (value != null) context.read<ScreeningsNotifier>().setFilter(value);
      },
    ),
  );
  Widget _list(ScreeningsNotifier state) => LayoutBuilder(
    builder: (context, size) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      return RefreshIndicator(
        onRefresh:
            () =>
                state.busy
                    ? Future.value()
                    : context.read<ScreeningsNotifier>().load(),
        child:
            size.maxWidth >= 600
                ? GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 460,
                    mainAxisExtent: 180 + 150 * scale,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: state.items.length,
                  itemBuilder: (_, i) => _card(state.items[i], state),
                )
                : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount: state.items.length,
                  separatorBuilder: (_, i) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _card(state.items[i], state),
                ),
      );
    },
  );
  Widget _card(Screening item, ScreeningsNotifier state) => Card(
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
            Text(dateLabel(item.startsAt)),
            Text(item.venue),
            Text('${item.seats} чел. · ${item.budget.toStringAsFixed(0)} ₸'),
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
}
