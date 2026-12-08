part of 'screening_detail_screen.dart';

class _ScreeningDetailScreenState extends State<ScreeningDetailScreen> {
  late Future<ScreeningProgram> _future;
  @override
  void initState() {
    super.initState();
    _future = widget.load(widget.id);
  }

  void _reload() {
    final next = widget.load(widget.id);
    setState(() {
      _future = next;
    });
  }

  Future<void> _edit(ScreeningProgram data) async {
    final result = await Navigator.pushNamed(
      context,
      Routes.form,
      arguments: data.screening,
    );
    if (result != null && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Программа встречи')),
    body: FutureBuilder<ScreeningProgram>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final error = snapshot.error;
        return StatePanel(
          state:
              snapshot.connectionState != ConnectionState.done
                  ? LoadState.loading
                  : error != null
                  ? LoadState.error
                  : LoadState.data,
          error:
              error is ApiException
                  ? error
                  : const BadResponseException('ScreeningProgram'),
          retry: _reload,
          onGone: () => Navigator.pop(context),
          child: data == null ? const SizedBox.shrink() : _content(data),
        );
      },
    ),
  );
  Widget _content(ScreeningProgram data) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 800),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ShowPoster(data.show, width: 160, height: 200),
          const SizedBox(height: 20),
          Text(
            data.show.name,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 12),
          Text('${data.show.ratingLabel} · ${data.show.genres.join(', ')}'),
          const SizedBox(height: 20),
          Text(
            data.screening.venue,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(dateLabel(data.screening.startsAt)),
          Text(
            'До ${dateLabel(data.screening.endsAt)} · ${data.screening.durationMinutes} мин.',
          ),
          const SizedBox(height: 16),
          Text('${data.screening.seats} участников'),
          Text('Бюджет: ${data.screening.budget.toStringAsFixed(0)} ₸'),
          Text(
            'На участника: ${data.screening.costPerPerson.toStringAsFixed(0)} ₸',
          ),
          Text(data.screening.statusLabel),
          if (data.screening.notes?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(data.screening.notes ?? ''),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => _edit(data),
            child: const Text('Изменить встречу'),
          ),
        ],
      ),
    ),
  );
}
