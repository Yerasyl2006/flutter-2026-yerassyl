part of 'settings_screen.dart';

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;
  Future<void> _photo() async {
    setState(() => _busy = true);
    try {
      if (kIsWeb) {
        final selected = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 1000,
          imageQuality: 85,
        );
        if (selected != null && mounted) {
          await context.read<SettingsNotifier>().savePhoto(selected.path);
        }
        return;
      }
      final status = await Permission.camera.request();
      if (!mounted) return;
      if (status.isPermanentlyDenied) {
        final open = await showDialog<bool>(
          context: context,
          builder:
              (c) => AlertDialog(
                title: const Text('Разрешите доступ к камере'),
                content: const Text(
                  'Откройте настройки приложения и включите камеру.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Отмена'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Настройки'),
                  ),
                ],
              ),
        );
        if (open == true) await openAppSettings();
        return;
      }
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Камера недоступна: доступ отклонён или ограничен.'),
          ),
        );
        return;
      }
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1000,
        imageQuality: 85,
      );
      if (photo == null || !mounted) return;
      await context.read<SettingsNotifier>().savePhoto(photo.path);
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Камера недоступна: ${e.code}')));
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorText(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    final auth = context.watch<AuthNotifier>();
    return _screen(context, settings, auth);
  }

  Widget _screen(
    BuildContext context,
    SettingsNotifier settings,
    AuthNotifier auth,
  ) {
    return Scaffold(
      appBar: AppBar(title: const Text('Твой профиль')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 52,
              backgroundImage:
                  settings.photo != null
                      ? (kIsWeb
                          ? NetworkImage(settings.photo!)
                          : FileImage(File(settings.photo!)))
                      : null,
              child:
                  settings.photo == null
                      ? const Icon(Icons.person_outline, size: 48)
                      : null,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: _busy ? null : _photo,
              icon:
                  _busy
                      ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.camera_alt_outlined),
              label: Text(kIsWeb ? 'Выбрать фото' : 'Сделать фото'),
            ),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Тёмная тема'),
            subtitle: const Text('Сохранится после перезапуска'),
            value: settings.dark,
            onChanged: (v) => context.read<SettingsNotifier>().setDark(v),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: settings.defaultFilter,
            decoration: const InputDecoration(
              labelText: 'Фильтр поездок при запуске',
            ),
            items: const [
              DropdownMenuItem(value: 'all', child: Text('Все')),
              DropdownMenuItem(value: 'planned', child: Text('В планах')),
              DropdownMenuItem(value: 'booked', child: Text('Забронированы')),
              DropdownMenuItem(value: 'visited', child: Text('Завершены')),
            ],
            onChanged: (v) {
              if (v != null) context.read<SettingsNotifier>().setFilter(v);
            },
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('О SaparGo'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          if (Env.useFakes)
            const ListTile(
              leading: Icon(Icons.offline_bolt_outlined),
              title: Text('Автономный учебный режим'),
              subtitle: Text(
                'Данные каталога встроены, поездки сохраняются на устройстве.',
              ),
            ),
          const SizedBox(height: 16),
          if (auth.error != null) Text(errorText(auth.error!)),
          AsyncButton(
            busy: auth.busy,
            onPressed: () => context.read<AuthNotifier>().logout(),
            icon: Icons.logout,
            label: 'Выйти',
          ),
        ],
      ),
    );
  }
}
