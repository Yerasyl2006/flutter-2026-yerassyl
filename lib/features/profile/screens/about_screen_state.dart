part of 'about_screen.dart';

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();
  Future<void> _attribution() async {
    try {
      final ok = await launchUrl(
        Uri.https('www.omdbapi.com', '/'),
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) showFailure(context, 'Не удалось открыть OMDb.');
    } on Exception {
      if (mounted) showFailure(context, 'Не удалось открыть OMDb.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('О CampusScreen')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: _items(context),
        ),
      ),
    ),
  );
  List<Widget> _items(BuildContext context) => [
    const Icon(Icons.local_movies_outlined, size: 72),
    const SizedBox(height: 20),
    Text('CampusScreen', style: Theme.of(context).textTheme.headlineLarge),
    const SizedBox(height: 12),
    const Text(
      'Студенческий киноклуб выбирает фильмы и сериалы и планирует совместные просмотры: время, место, участники и общий бюджет.',
    ),
    const SizedBox(height: 24),
    FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        return ListTile(
          title: const Text('Версия'),
          subtitle: Text(
            info == null
                ? 'Загрузка…'
                : '${info.version} (${info.buildNumber})',
          ),
        );
      },
    ),
    ListTile(
      title: const Text('Сборка'),
      subtitle: Text(
        kReleaseMode
            ? 'release'
            : kProfileMode
            ? 'profile'
            : 'debug',
      ),
    ),
    const ListTile(title: Text('Окружение'), subtitle: Text(Env.name)),
    ListTile(
      title: const Text('Данные'),
      subtitle: Text(
        Env.fakes ? 'Fake repositories · без сети' : 'HTTP repositories',
      ),
    ),
    ListTile(
      title: const Text('Сервер встреч'),
      subtitle: Text(Env.host.isEmpty ? 'Не настроен' : Env.host),
    ),
    const ListTile(title: Text('Каталог'), subtitle: Text(Env.catalogue)),
    const ListTile(
      title: Text('Разработчики'),
      subtitle: Text('Erasyl и Бекарыс'),
    ),
    TextButton(
      onPressed: _attribution,
      child: const Text('Данные фильмов: OMDb · CC BY-NC 4.0'),
    ),
    OutlinedButton(
      onPressed:
          () => showLicensePage(
            context: context,
            applicationName: 'CampusScreen',
          ),
      child: const Text('Лицензии пакетов'),
    ),
  ];
}
