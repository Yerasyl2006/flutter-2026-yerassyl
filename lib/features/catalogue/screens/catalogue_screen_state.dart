part of 'catalogue_screen.dart';

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogueNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Что посмотрим?')),
      body: Column(
        children: [
          _search(state),
          if (state.stale) _banner(state),
          Expanded(
            child: StatePanel(
              state: state.state,
              error: state.error,
              retry: () {
                if (state.items.isEmpty && state.error == null) {
                  _query.clear();
                  context.read<CatalogueNotifier>().load('');
                } else {
                  context.read<CatalogueNotifier>().load();
                }
              },
              empty: 'По этому запросу ничего не найдено',
              action: 'Сбросить поиск',
              child: _results(state.items),
            ),
          ),
        ],
      ),
    );
  }

  Widget _search(CatalogueNotifier state) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
    child: TextField(
      controller: _query,
      onChanged: (value) => context.read<CatalogueNotifier>().search(value),
      onSubmitted: (value) => context.read<CatalogueNotifier>().load(value),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Найти фильм или сериал',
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
                  tooltip: 'Очистить',
                  onPressed: () {
                    _query.clear();
                    context.read<CatalogueNotifier>().load('');
                  },
                  icon: const Icon(Icons.close),
                ),
      ),
    ),
  );
  Widget _banner(CatalogueNotifier state) => MaterialBanner(
    content: Text('Без сети · сохранено ${cacheAge(state.savedAt)}'),
    actions: [
      TextButton(
        onPressed: () => context.read<CatalogueNotifier>().load(),
        child: const Text('Повторить'),
      ),
    ],
  );
  Widget _results(List<ShowItem> shows) => LayoutBuilder(
    builder: (context, size) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      return RefreshIndicator(
        onRefresh: () => context.read<CatalogueNotifier>().load(),
        child: Column(
          children: [
            if (scale < 1.5 && size.maxHeight > 500)
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: ClubHero(
                  label: 'CAMPUSSCREEN / КИНОКЛУБ',
                  title: 'Хорошая история.\nСвоя компания.',
                  subtitle: 'Выбери фильм и запланируй вечер вместе.',
                ),
              ),
            Expanded(
              child:
                  size.maxWidth >= 600
                      ? GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 420,
                          mainAxisExtent: 210 + 100 * scale,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: shows.length,
                        itemBuilder: (_, i) => _tile(shows[i], true),
                      )
                      : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                        itemCount: shows.length,
                        separatorBuilder: (_, i) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _tile(shows[i], false),
                      ),
            ),
          ],
        ),
      );
    },
  );
  Widget _tile(ShowItem show, bool wide) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Navigator.pushNamed(context, Routes.show, arguments: show),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child:
            wide
                ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShowPoster(show, width: double.infinity, height: 140),
                    const SizedBox(height: 12),
                    Text(
                      show.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${show.ratingLabel} · ${show.genres.take(2).join(', ')}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                )
                : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShowPoster(show),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            show.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            show.genres.isEmpty
                                ? 'Фильм / сериал'
                                : show.genres.take(2).join(' · '),
                          ),
                          const SizedBox(height: 6),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xffC38A21),
                                size: 19,
                              ),
                              Text(
                                show.ratingLabel,
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              Text(
                                '· Подробнее',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
      ),
    ),
  );
}
