part of 'catalogue_screen.dart';

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogueNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Открывай мир')),
      body: Column(
        children: [
          _searchField(state),
          if (state.stale)
            MaterialBanner(
              content: Text(
                'Нет сети. Сохранённый каталог: ${state.savedAt?.toLocal().toString().substring(0, 16) ?? ""}',
              ),
              actions: [
                TextButton(
                  onPressed: () => context.read<CatalogueNotifier>().load(),
                  child: const Text('Повторить'),
                ),
              ],
            ),
          Expanded(
            child: StateView(
              state: state.state,
              error: state.error,
              retry: () => context.read<CatalogueNotifier>().load(),
              emptyText: 'Страны не найдены. Попробуйте другое название.',
              child: _countries(state.items),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField(CatalogueNotifier state) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
    child: TextField(
      controller: _search,
      enabled: !state.busy,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Поиск',
        prefixIcon: const Icon(Icons.search),
        suffixIcon:
            state.busy
                ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                : IconButton(
                  tooltip: 'Очистить поиск',
                  onPressed: () {
                    _search.clear();
                    context.read<CatalogueNotifier>().load('');
                  },
                  icon: const Icon(Icons.close),
                ),
      ),
      onSubmitted: (q) => context.read<CatalogueNotifier>().load(q),
    ),
  );

  Widget _countries(List<Country> items) => RefreshIndicator(
    onRefresh: () => context.read<CatalogueNotifier>().load(),
    child: LayoutBuilder(
      builder:
          (context, bounds) =>
              bounds.maxWidth >= 600
                  ? GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 380,
                          mainAxisExtent: 150,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => _card(items[i]),
                  )
                  : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _card(items[i]),
                  ),
    ),
  );
  Widget _card(Country country) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap:
          () => Navigator.pushNamed(context, Routes.detail, arguments: country),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              child: Text(
                country.code,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text('${country.capital ?? "—"} · ${country.region}'),
                ],
              ),
            ),
            const Icon(Icons.north_east, size: 20),
          ],
        ),
      ),
    ),
  );
}
