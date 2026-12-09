part of 'show_detail_loader.dart';

class _ShowDetailLoaderState extends State<ShowDetailLoader> {
  late Future<ShowItem> _future = widget.load(widget.id);
  void _retry() {
    final next = widget.load(widget.id);
    setState(() {
      _future = next;
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ShowItem>(
    future: _future,
    builder: (context, snapshot) {
      final data = snapshot.data;
      if (data != null) return ShowDetailScreen(show: data);
      final error = snapshot.error;
      return Scaffold(
        appBar: AppBar(title: const Text('О фильме')),
        body: StatePanel(
          state: error == null ? LoadState.loading : LoadState.error,
          error:
              error is ApiException
                  ? error
                  : error == null
                  ? null
                  : const BadResponseException('OMDb.detail'),
          retry: _retry,
          onGone: () => Navigator.pop(context),
          child: const SizedBox.shrink(),
        ),
      );
    },
  );
}
