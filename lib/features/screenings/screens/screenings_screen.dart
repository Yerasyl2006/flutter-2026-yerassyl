import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routes.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/load_state.dart';
import '../../../core/widgets/state_panel.dart';
import '../../../core/widgets/formatters.dart';
import '../models/screening.dart';
import '../widgets/screenings_overview.dart';
import '../state/screenings_notifier.dart';

part 'screenings_screen_state.dart';

class ScreeningsScreen extends StatefulWidget {
  const ScreeningsScreen({super.key, required this.chooseShow});
  final VoidCallback chooseShow;
  @override
  State<ScreeningsScreen> createState() => _ScreeningsScreenState();
}
