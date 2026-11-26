import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CounterModel(),
      child: const MaterialApp(home: CounterScreen()),
    ),
  );
}

class CounterModel extends ChangeNotifier {
  int _count = 0;

  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();
  }
}

class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key, this.details = false});

  final bool details;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;

    return Scaffold(
      appBar: AppBar(title: Text(details ? 'Second screen' : 'Counter')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Count: $count',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            FilledButton(
              onPressed: () => context.read<CounterModel>().increment(),
              child: const Text('Increment'),
            ),
            if (!details)
              TextButton(
                onPressed:
                    () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const CounterScreen(details: true),
                      ),
                    ),
                child: const Text('Open second screen'),
              ),
          ],
        ),
      ),
    );
  }
}
