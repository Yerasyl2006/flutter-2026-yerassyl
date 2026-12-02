import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routes.dart';
import '../../../core/state/load_state.dart';
import '../../../core/widgets/state_view.dart';
import '../models/trip.dart';
import '../state/trips_notifier.dart';

part 'collection_screen_state.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});
  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}
