import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/catalogue/screens/catalogue_screen.dart';
import '../../features/screenings/screens/screenings_screen.dart';
import '../../features/screenings/widgets/meeting_badge.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/state/profile_notifier.dart';
part 'home_shell_state.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}
