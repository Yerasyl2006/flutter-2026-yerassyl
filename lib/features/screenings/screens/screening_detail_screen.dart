import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/routes.dart';
import '../../../core/state/load_state.dart';
import '../../../core/widgets/state_panel.dart';
import '../../../core/widgets/formatters.dart';
import '../../catalogue/widgets/show_poster.dart';
import '../models/screening_program.dart';

part 'screening_detail_screen_state.dart';

class ScreeningDetailScreen extends StatefulWidget {
  const ScreeningDetailScreen({
    super.key,
    required this.id,
    required this.load,
  });
  final String id;
  final Future<ScreeningProgram> Function(String id) load;
  @override
  State<ScreeningDetailScreen> createState() => _ScreeningDetailScreenState();
}
