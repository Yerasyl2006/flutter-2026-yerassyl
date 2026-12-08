part of 'home_shell.dart';

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileNotifier>().profile;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const CatalogueScreen(),
          ScreeningsScreen(chooseShow: () => setState(() => _index = 0)),
          ProfileScreen(initialName: profile.name),
        ],
      ),
      bottomNavigationBar: NavigationBar(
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
    );
  }
}
