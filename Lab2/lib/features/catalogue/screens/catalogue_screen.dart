import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routes.dart';
import '../../../core/widgets/state_view.dart';
import '../models/country.dart';
import '../state/catalogue_notifier.dart';

part 'catalogue_screen_state.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}
