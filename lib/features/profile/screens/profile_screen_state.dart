part of 'profile_screen.dart';

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );
  bool _camera = false;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (_form.currentState?.validate() != true) return;
    final state = context.read<ProfileNotifier>();
    final ok = await state.save(
      state.profile.copyWith(name: _name.text.trim()),
    );
    if (mounted) {
      showFailure(
        context,
        ok
            ? 'Название сохранено'
            : state.error == null
            ? 'Не удалось сохранить'
            : messageFor(state.error as ApiException),
      );
    }
  }

  Future<void> _photo() async {
    if (_camera) return;
    setState(() => _camera = true);
    try {
      if (!kIsWeb) {
        final permission = await Permission.camera.request();
        if (!mounted) return;
        if (permission.isPermanentlyDenied) {
          if (await confirmAction(
                context,
                'Доступ к камере',
                'Разрешите камеру в настройках приложения.',
              ) &&
              mounted) {
            await openAppSettings();
          }
          return;
        }
        if (!permission.isGranted) {
          showFailure(context, 'Доступ к камере отклонён или ограничен.');
          return;
        }
      }
      final file = await ImagePicker().pickImage(
        source: kIsWeb ? ImageSource.gallery : ImageSource.camera,
        maxWidth: 1000,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final state = context.read<ProfileNotifier>();
      if (!await state.photo(file) && mounted) {
        showFailure(
          context,
          state.error == null
              ? 'Не удалось сохранить фото'
              : messageFor(state.error as ApiException),
        );
      }
    } on PlatformException {
      if (mounted) showFailure(context, 'Не удалось открыть камеру или файл.');
    } finally {
      if (mounted) setState(() => _camera = false);
    }
  }

  Future<void> _logout() async {
    if (await confirmAction(
          context,
          'Выйти из клуба?',
          'Сессия будет завершена на этом устройстве.',
        ) &&
        mounted) {
      await context.read<AuthNotifier>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileNotifier>();
    final auth = context.watch<AuthNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Мой клуб')),
      body: StatePanel(
        state: state.state,
        error: state.error,
        retry: () => context.read<ProfileNotifier>().load(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: _settings(state, auth),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _settings(ProfileNotifier state, AuthNotifier auth) {
    final value = state.profile;
    final photo = value.photo;
    return [
      Center(
        child: CircleAvatar(
          radius: 52,
          backgroundImage:
              photo == null
                  ? null
                  : kIsWeb
                  ? NetworkImage(photo)
                  : FileImage(File(photo)),
          child:
              photo == null
                  ? const Icon(Icons.groups_outlined, size: 46)
                  : null,
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: TextButton.icon(
          onPressed: _camera || state.busy ? null : _photo,
          icon:
              _camera
                  ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Icon(Icons.photo_camera_outlined),
          label: Text(kIsWeb ? 'Выбрать фото' : 'Фото клуба'),
        ),
      ),
      const SizedBox(height: 24),
      Form(
        key: _form,
        child: TextFormField(
          key: const Key('club-name'),
          controller: _name,
          enabled: !state.busy,
          decoration: const InputDecoration(labelText: 'Название клуба'),
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _saveName(),
          validator:
              (v) => (v?.trim().length ?? 0) < 2 ? 'Минимум 2 символа' : null,
        ),
      ),
      const SizedBox(height: 12),
      AsyncButton(
        busy: state.busy,
        onPressed: _saveName,
        label: 'Сохранить название',
      ),
      const SizedBox(height: 24),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Тёмная тема'),
        value: value.dark,
        onChanged:
            state.busy
                ? null
                : (v) => context.read<ProfileNotifier>().save(
                  value.copyWith(dark: v),
                ),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        isExpanded: true,
        itemHeight: null,
        value: value.filter,
        decoration: const InputDecoration(
          labelText: 'Показывать встречи по умолчанию',
        ),
        items: const [
          DropdownMenuItem(value: 'all', child: Text('Все')),
          DropdownMenuItem(value: 'planned', child: Text('Запланированные')),
          DropdownMenuItem(value: 'completed', child: Text('Завершённые')),
          DropdownMenuItem(value: 'cancelled', child: Text('Отменённые')),
        ],
        onChanged:
            state.busy
                ? null
                : (v) {
                  if (v != null) {
                    context.read<ProfileNotifier>().save(
                      value.copyWith(filter: v),
                    );
                  }
                },
      ),
      const SizedBox(height: 24),
      OutlinedButton.icon(
        onPressed: () => Navigator.pushNamed(context, Routes.about),
        icon: const Icon(Icons.info_outline),
        label: const Text('О приложении'),
      ),
      const SizedBox(height: 12),
      if (state.error != null) Text(messageFor(state.error as ApiException)),
      if (auth.error != null) Text(messageFor(auth.error as ApiException)),
      AsyncButton(
        busy: auth.busy,
        onPressed: _logout,
        label: 'Выйти из аккаунта',
      ),
    ];
  }
}
