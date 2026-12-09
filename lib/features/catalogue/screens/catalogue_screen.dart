import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routes.dart';
import '../../../core/widgets/club_hero.dart';
import '../../../core/widgets/state_panel.dart';
import '../../../core/widgets/formatters.dart';
import '../models/show_item.dart';
import '../state/catalogue_notifier.dart';
import '../widgets/show_poster.dart';

part 'catalogue_screen_state.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}
