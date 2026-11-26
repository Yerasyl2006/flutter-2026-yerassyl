import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  final repository = FakeItemsRepository();

  runApp(
    ChangeNotifierProvider(
      create: (_) {
        final model = ItemsModel(repository);
        unawaited(model.load());
        return model;
      },
      child: MaterialApp(home: ItemsScreen(repository: repository)),
    ),
  );
}

abstract interface class ItemsRepository {
  Future<List<String>> fetch();
}

enum FakeResponse { data, failure, empty }

class FakeItemsRepository implements ItemsRepository {
  FakeResponse nextResponse = FakeResponse.data;

  @override
  Future<List<String>> fetch() async {
    final response = nextResponse;
    nextResponse = FakeResponse.data;
    await Future<void>.delayed(const Duration(milliseconds: 500));

    return switch (response) {
      FakeResponse.data => const ['Leanne Graham', 'Ervin Howell'],
      FakeResponse.failure => throw const FakeFetchException(),
      FakeResponse.empty => const [],
    };
  }
}

class FakeFetchException implements Exception {
  const FakeFetchException();
}

sealed class ItemsState {
  const ItemsState();
}

class ItemsLoading extends ItemsState {
  const ItemsLoading();
}

class ItemsError extends ItemsState {
  const ItemsError();
}

class ItemsEmpty extends ItemsState {
  const ItemsEmpty();
}

class ItemsData extends ItemsState {
  const ItemsData(this.items);

  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repository);

  final ItemsRepository _repository;
  ItemsState _state = const ItemsLoading();
  bool _loading = false;
  bool _disposed = false;

  ItemsState get state => _state;

  Future<void> load() async {
    if (_loading || _disposed) return;

    _loading = true;
    _state = const ItemsLoading();
    notifyListeners();
    try {
      final items = await _repository.fetch();
      _state = items.isEmpty ? const ItemsEmpty() : ItemsData(items);
    } on Exception {
      _state = const ItemsError();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({required this.repository, super.key});

  final FakeItemsRepository repository;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItemsModel>().state;

    Future<void> load([FakeResponse response = FakeResponse.data]) {
      repository.nextResponse = response;
      return context.read<ItemsModel>().load();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Repository states')),
      body: switch (state) {
        ItemsLoading() => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading items'),
        ),
        ItemsError() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load items.'),
              FilledButton(onPressed: () => load(), child: const Text('Retry')),
            ],
          ),
        ),
        ItemsEmpty() => const Center(child: Text('No items found.')),
        ItemsData(:final items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, index) => ListTile(title: Text(items[index])),
        ),
      },
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: state is ItemsLoading ? null : () => load(),
                child: const Text('Load data'),
              ),
              OutlinedButton(
                onPressed:
                    state is ItemsLoading
                        ? null
                        : () => load(FakeResponse.failure),
                child: const Text('Fail once'),
              ),
              OutlinedButton(
                onPressed:
                    state is ItemsLoading
                        ? null
                        : () => load(FakeResponse.empty),
                child: const Text('Load empty'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
