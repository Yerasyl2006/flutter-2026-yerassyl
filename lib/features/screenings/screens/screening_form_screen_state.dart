part of 'screening_form_screen.dart';

class _ScreeningFormScreenState extends State<ScreeningFormScreen> {
  final _form = GlobalKey<FormState>();
  final _venue = TextEditingController(),
      _seats = TextEditingController(),
      _budget = TextEditingController(),
      _notes = TextEditingController();
  final _startText = TextEditingController(),
      _endText = TextEditingController();
  late DateTime _start, _end;
  late String _status;
  late int _score;
  bool _dirty = false, _allowPop = false;
  @override
  void initState() {
    super.initState();
    final item = widget.screening;
    final today = DateTime.now();
    _start =
        item?.startsAt ?? DateTime(today.year, today.month, today.day + 1, 18);
    _end =
        item?.endsAt ??
        _start.add(Duration(minutes: widget.show?.runtime ?? 90));
    _startText.text = dateLabel(_start);
    _endText.text = dateLabel(_end);
    _venue.text = item?.venue ?? '';
    _seats.text = '${item?.seats ?? 6}';
    _budget.text = item?.budget.toStringAsFixed(0) ?? '';
    _notes.text = item?.notes ?? '';
    _status = item?.status ?? 'planned';
    _score = item?.score ?? 0;
  }

  @override
  void dispose() {
    for (final c in [_venue, _seats, _budget, _notes, _startText, _endText]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(bool start) async {
    final initial = start ? _start : _end;
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      final result = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      );
      if (start) {
        _start = result;
        _startText.text = dateLabel(result);
      } else {
        _end = result;
        _endText.text = dateLabel(result);
      }
      _dirty = true;
    });
  }

  void _finish([Screening? result]) {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, result);
    });
  }

  Future<void> _back() async {
    if (context.read<ScreeningsNotifier>().busy) return;
    if (await confirmAction(
          context,
          'Выйти без сохранения?',
          'Изменения встречи будут потеряны.',
        ) &&
        mounted) {
      _finish();
    }
  }

  Future<void> _save() async {
    if (_form.currentState?.validate() != true) return;
    final old = widget.screening;
    final show = widget.show;
    if (old == null && show == null) {
      showFailure(context, 'Сначала выберите сериал в каталоге.');
      return;
    }
    final state = context.read<ScreeningsNotifier>();
    final result = await state.save(
      Screening(
        id: old?.id ?? '',
        showId: old?.showId ?? show?.id ?? 0,
        showTitle: old?.showTitle ?? show?.name ?? '',
        startsAt: _start,
        endsAt: _end,
        venue: _venue.text.trim(),
        seats: int.parse(_seats.text),
        budget: double.parse(_budget.text.replaceAll(',', '.')),
        notes: _notes.text.trim(),
        status: _status,
        score: _score,
      ),
    );
    if (!mounted) return;
    if (result == null) {
      if (state.error != null) {
        showFailure(context, messageFor(state.error as ApiException));
      }
      return;
    }
    _finish(result);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<ScreeningsNotifier>().busy;
    return PopScope(
      canPop: _allowPop || (!_dirty && !busy),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !busy) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.screening == null ? 'Новая встреча' : 'Изменить встречу',
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onChanged: () {
                  if (!_dirty) setState(() => _dirty = true);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _fields(busy),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(bool busy) => [
    Text(
      widget.screening?.showTitle ?? widget.show?.name ?? 'Выберите сериал',
      style: Theme.of(context).textTheme.headlineSmall,
    ),
    const SizedBox(height: 24),
    TextFormField(
      key: const Key('venue'),
      controller: _venue,
      enabled: !busy,
      decoration: const InputDecoration(labelText: 'Место встречи'),
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator:
          (v) => (v?.trim().length ?? 0) < 2 ? 'Укажите место встречи' : null,
    ),
    const SizedBox(height: 16),
    TextFormField(
      key: const Key('start'),
      controller: _startText,
      readOnly: true,
      enabled: !busy,
      onTap: () => _pick(true),
      decoration: const InputDecoration(
        labelText: 'Начало',
        suffixIcon: Icon(Icons.event),
      ),
    ),
    const SizedBox(height: 16),
    TextFormField(
      key: const Key('end'),
      controller: _endText,
      readOnly: true,
      enabled: !busy,
      onTap: () => _pick(false),
      decoration: const InputDecoration(
        labelText: 'Окончание',
        suffixIcon: Icon(Icons.event),
      ),
      validator:
          (_) =>
              !_end.isAfter(_start)
                  ? 'Окончание должно быть позже начала'
                  : null,
    ),
    const SizedBox(height: 16),
    TextFormField(
      key: const Key('seats'),
      controller: _seats,
      enabled: !busy,
      decoration: const InputDecoration(labelText: 'Участники'),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (v) {
        final n = int.tryParse(v ?? '');
        return n == null || n < 1 || n > 100 ? 'От 1 до 100 участников' : null;
      },
    ),
    const SizedBox(height: 16),
    TextFormField(
      key: const Key('budget'),
      controller: _budget,
      enabled: !busy,
      decoration: const InputDecoration(labelText: 'Общий бюджет, ₸'),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (v) {
        final n = double.tryParse((v ?? '').replaceAll(',', '.'));
        return n == null || !n.isFinite || n < 0
            ? 'Укажите неотрицательный бюджет'
            : null;
      },
    ),
    const SizedBox(height: 16),
    DropdownButtonFormField<String>(
      isExpanded: true,
      itemHeight: null,
      value: _status,
      decoration: const InputDecoration(labelText: 'Статус'),
      items: const [
        DropdownMenuItem(value: 'planned', child: Text('Запланирована')),
        DropdownMenuItem(value: 'completed', child: Text('Завершена')),
        DropdownMenuItem(value: 'cancelled', child: Text('Отменена')),
      ],
      onChanged:
          busy
              ? null
              : (value) {
                if (value != null) {
                  setState(() {
                    _status = value;
                    _dirty = true;
                  });
                }
              },
    ),
    const SizedBox(height: 16),
    TextFormField(
      key: const Key('notes'),
      controller: _notes,
      enabled: !busy,
      minLines: 2,
      maxLines: 5,
      maxLength: 600,
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: const InputDecoration(labelText: 'Заметки для клуба'),
    ),
    Text('Оценка встречи: $_score / 5'),
    Slider(
      value: _score.toDouble(),
      min: 0,
      max: 5,
      divisions: 5,
      label: '$_score',
      onChanged:
          busy
              ? null
              : (v) => setState(() {
                _score = v.toInt();
                _dirty = true;
              }),
    ),
    const SizedBox(height: 16),
    AsyncButton(busy: busy, onPressed: _save, label: 'Сохранить встречу'),
  ];
}
