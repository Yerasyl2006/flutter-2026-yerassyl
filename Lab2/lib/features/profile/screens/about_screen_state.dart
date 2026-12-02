part of 'about_screen.dart';

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();
  @override
  Widget build(BuildContext context) => _screen(context);
  Widget _screen(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('О SaparGo')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.travel_explore, size: 80, color: Color(0xff147D73)),
        const SizedBox(height: 20),
        Text(
          'SaparGo',
          style: Theme.of(context).textTheme.headlineLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        const Text(
          'Личный планировщик путешествий. Каталог стран и коллекция маршрутов с датами, бюджетом и впечатлениями.',
        ),
        FutureBuilder<PackageInfo>(
          future: _info,
          builder:
              (context, snapshot) => ListTile(
                title: const Text('Версия'),
                subtitle: Text(
                  snapshot.hasError
                      ? 'Недоступна'
                      : snapshot.hasData
                      ? '${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                      : 'Загрузка…',
                ),
              ),
        ),
        ListTile(
          title: const Text('Режим сборки'),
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
          title: const Text('Сервер поездок'),
          subtitle: Text(
            Env.useFakes ? 'Fake repositories · offline' : Env.host,
          ),
        ),
        const ListTile(
          title: Text('Каталог'),
          subtitle: Text(Env.catalogueHost),
        ),
        const ListTile(
          title: Text('Данные стран'),
          subtitle: Text(
            'APICountries / countries.dev. Сведения могут быть устаревшими.',
          ),
        ),
        OutlinedButton(
          onPressed:
              () =>
                  showLicensePage(context: context, applicationName: 'SaparGo'),
          child: const Text('Лицензии пакетов'),
        ),
      ],
    ),
  );
}
