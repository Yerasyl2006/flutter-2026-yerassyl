part of 'trip_form_screen.dart';

class _TripFormScreenState extends State<TripFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _country,
      _budget,
      _notes,
      _startText,
      _endText;
  late DateTime _start, _end;
  late String _status;
  late int _rating;
  bool _dirty = false, _allowPop = false;
  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _start = trip?.startDate ?? DateUtils.dateOnly(DateTime.now());
    _end = trip?.endDate ?? _start.add(const Duration(days: 7));
    _country = TextEditingController(
      text: trip?.countryName ?? widget.country?.name ?? '',
    );
    _budget = TextEditingController(
      text: trip?.budget.toStringAsFixed(0) ?? '',
    );
    _notes = TextEditingController(text: trip?.notes ?? '');
    _startText = TextEditingController(text: _date(_start));
    _endText = TextEditingController(text: _date(_end));
    _status = trip?.status ?? 'planned';
    _rating = trip?.rating ?? 0;
  }

  String _date(DateTime date) => date.toIso8601String().substring(0, 10);
  @override
  void dispose() {
    for (final c in [_country, _budget, _notes, _startText, _endText]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(bool start) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (start) {
        _start = selected;
        _startText.text = _date(selected);
      } else {
        _end = selected;
        _endText.text = _date(selected);
      }
      _dirty = true;
    });
  }

  Future<void> _back() async {
    if (context.read<TripsNotifier>().busy) return;
    final leave = await showDialog<bool>(
      context: context,
      builder:
          (c) => AlertDialog(
            title: const Text('Не сохранять изменения?'),
            content: const Text('Введённые данные будут потеряны.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Продолжить'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Выйти'),
              ),
            ],
          ),
    );
    if (leave == true && mounted) {
      setState(() => _allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  Future<void> _save() async {
    if (_form.currentState?.validate() != true) return;
    final state = context.read<TripsNotifier>();
    final trip = Trip(
      id: widget.trip?.id ?? '',
      countryCode: widget.trip?.countryCode ?? widget.country?.code ?? 'XX',
      countryName: _country.text.trim(),
      startDate: _start,
      endDate: _end,
      budget: double.parse(_budget.text.replaceAll(',', '.')),
      notes: _notes.text.trim(),
      status: _status,
      rating: _rating,
    );
    final saved = await state.save(trip);
    if (!mounted) return;
    if (saved == null) {
      if (state.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorText(state.error!))));
      }
      return;
    }
    setState(() {
      _dirty = false;
      _allowPop = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, saved);
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<TripsNotifier>().busy;
    return PopScope(
      canPop: _allowPop || (!_dirty && !busy),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !busy) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.trip == null ? 'Новая поездка' : 'Изменить поездку',
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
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
    TextFormField(
      controller: _country,
      enabled: !busy,
      decoration: const InputDecoration(labelText: 'Страна'),
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator:
          (v) => (v?.trim().length ?? 0) < 2 ? 'Введите название страны' : null,
    ),
    const SizedBox(height: 16),
    TextFormField(
      controller: _startText,
      readOnly: true,
      enabled: !busy,
      decoration: const InputDecoration(
        labelText: 'Начало',
        suffixIcon: Icon(Icons.calendar_today),
      ),
      onTap: () => _pick(true),
    ),
    const SizedBox(height: 16),
    TextFormField(
      controller: _endText,
      readOnly: true,
      enabled: !busy,
      decoration: const InputDecoration(
        labelText: 'Окончание',
        suffixIcon: Icon(Icons.calendar_today),
      ),
      onTap: () => _pick(false),
      validator:
          (_) =>
              _end.isBefore(_start)
                  ? 'Окончание не может быть раньше начала'
                  : null,
    ),
    const SizedBox(height: 16),
    TextFormField(
      controller: _budget,
      enabled: !busy,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Бюджет, ₸'),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (v) {
        final n = double.tryParse((v ?? '').replaceAll(',', '.'));
        return n == null || !n.isFinite || n < 0
            ? 'Введите неотрицательную сумму'
            : null;
      },
    ),
    const SizedBox(height: 16),
    DropdownButtonFormField<String>(
      value: _status,
      decoration: const InputDecoration(labelText: 'Статус'),
      items: const [
        DropdownMenuItem(value: 'planned', child: Text('В планах')),
        DropdownMenuItem(value: 'booked', child: Text('Забронирована')),
        DropdownMenuItem(value: 'visited', child: Text('Завершена')),
      ],
      onChanged:
          busy
              ? null
              : (v) {
                if (v != null) {
                  setState(() {
                    _status = v;
                    _dirty = true;
                  });
                }
              },
    ),
    const SizedBox(height: 16),
    TextFormField(
      controller: _notes,
      textInputAction: TextInputAction.done,
      enabled: !busy,
      minLines: 3,
      maxLines: 5,
      maxLength: 1000,
      decoration: const InputDecoration(labelText: 'Заметки'),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
    Text('Рейтинг: $_rating / 5'),
    Slider(
      value: _rating.toDouble(),
      min: 0,
      max: 5,
      divisions: 5,
      label: '$_rating',
      onChanged:
          busy
              ? null
              : (v) => setState(() {
                _rating = v.toInt();
                _dirty = true;
              }),
    ),
    const SizedBox(height: 16),
    AsyncButton(busy: busy, onPressed: _save, label: 'Сохранить поездку'),
  ];
}
