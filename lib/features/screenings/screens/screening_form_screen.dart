import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/async_button.dart';
import '../../../core/widgets/state_panel.dart';
import '../../../core/widgets/formatters.dart';
import '../../../core/api/api_exception.dart';
import '../../catalogue/models/show_item.dart';
import '../models/screening.dart';
import '../state/screenings_notifier.dart';

part 'screening_form_screen_state.dart';

class ScreeningFormScreen extends StatefulWidget {
  const ScreeningFormScreen({super.key, this.show, this.screening});
  final ShowItem? show;
  final Screening? screening;
  @override
  State<ScreeningFormScreen> createState() => _ScreeningFormScreenState();
}
