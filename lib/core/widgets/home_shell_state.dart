part of 'home_shell.dart';

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileNotifier>().profile;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: IndexedStack(
              index: _index,
              children: [
                const CatalogueScreen(),
                ScreeningsScreen(chooseShow: () => setState(() => _index = 0)),
                ProfileScreen(initialName: profile.name),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _navigation(),
    );
  }

  Widget _navigation() => SafeArea(
    top: false,
    child: Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: .07),
            blurRadius: 30,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.movie_outlined),
              label: 'Каталог',
            ),
            NavigationDestination(icon: MeetingBadge(), label: 'Встречи'),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              label: 'Мой клуб',
            ),
          ],
        ),
      ),
    ),
  );
}
