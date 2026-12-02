import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/collection/state/trips_notifier.dart';

class TripCountBadge extends StatelessWidget {
  const TripCountBadge({super.key});
  @override
  Widget build(BuildContext context) {
    // Only the count changes this widget; loading/error updates do not rebuild it.
    final count = context.select<TripsNotifier, int>((state) => state.count);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.luggage_outlined),
    );
  }
}
