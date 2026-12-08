import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/screenings_notifier.dart';

class MeetingBadge extends StatelessWidget {
  const MeetingBadge({super.key});
  @override
  Widget build(BuildContext context) {
    // Rebuild only when the number of meetings changes, not on loading/error.
    final count = context.select<ScreeningsNotifier, int>(
      (state) => state.count,
    );
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.event_seat_outlined),
    );
  }
}
