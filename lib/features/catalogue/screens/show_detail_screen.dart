import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/routes.dart';
import '../../../core/widgets/formatters.dart';
import '../models/show_item.dart';
import '../widgets/show_poster.dart';

class ShowDetailScreen extends StatelessWidget {
  const ShowDetailScreen({super.key, required this.show});
  final ShowItem show;
  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(show.url);
    try {
      final opened =
          uri != null &&
          uri.scheme == 'https' &&
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        showFailure(context, 'Не удалось открыть страницу.');
      }
    } on Exception {
      if (context.mounted) showFailure(context, 'Не удалось открыть страницу.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('О фильме')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: _content(context),
        ),
      ),
    ),
  );
  List<Widget> _content(BuildContext context) => [
    Align(
      alignment: Alignment.centerLeft,
      child: ShowPoster(show, width: 160, height: 210),
    ),
    const SizedBox(height: 24),
    Text(show.name, style: Theme.of(context).textTheme.headlineLarge),
    const SizedBox(height: 12),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: show.genres.map((g) => Chip(label: Text(g))).toList(),
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.star_outline),
      title: Text(show.ratingLabel),
      subtitle: const Text('Рейтинг источника'),
    ),
    Text(
      show.runtime == null
          ? 'Длительность не указана'
          : 'Длительность: ${show.runtime} мин.',
    ),
    if (show.premiered != null) Text('Премьера: ${show.premiered?.year}'),
    const SizedBox(height: 18),
    Text(
      show.plainSummary.isEmpty
          ? 'Описание пока отсутствует.'
          : show.plainSummary,
    ),
    const SizedBox(height: 24),
    FilledButton.icon(
      onPressed:
          () => Navigator.pushNamed(context, Routes.form, arguments: show),
      icon: const Icon(Icons.event_available),
      label: const Text('Запланировать встречу'),
    ),
    const SizedBox(height: 10),
    OutlinedButton(
      onPressed: () => _open(context),
      child: const Text('Открыть источник'),
    ),
  ];
}
