import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/async_button.dart';
import '../../../core/widgets/state_view.dart';
import '../../catalogue/models/country.dart';
import '../models/trip.dart';
import '../state/trips_notifier.dart';

part 'trip_form_screen_state.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.trip, this.country});
  final Trip? trip;
  final Country? country;
  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}
