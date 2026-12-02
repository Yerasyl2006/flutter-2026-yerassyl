import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/routes.dart';
import '../../collection/models/trip.dart';
import '../models/country.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key, required this.country});
  final Country country;
  Future<void> _openMap(BuildContext context) async {
    try {
      final opened = await launchUrl(
        country.mapUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось открыть карту.')),
        );
      }
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Приложение для ссылки недоступно.')),
        );
      }
    }
  }

  Future<void> _add(BuildContext context) async {
    final trip = await Navigator.pushNamed(
      context,
      Routes.form,
      arguments: country,
    );
    if (trip is Trip && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Поездка добавлена в коллекцию')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _screen(context);
  Widget _screen(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(country.name)),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(36),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Text(
                  country.emoji,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 100),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                country.name,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text(
                country.region,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              _row(
                Icons.location_city,
                'Столица',
                country.capital ?? 'Не указана',
              ),
              _row(
                Icons.people_outline,
                'Население',
                country.population.toString(),
              ),
              _row(Icons.translate, 'Языки', country.languages.join(', ')),
              _row(
                Icons.payments_outlined,
                'Валюта',
                country.currency ?? 'Не указана',
              ),
              _row(
                Icons.flag_outlined,
                'Флаг',
                country.flags.svg.isEmpty
                    ? 'Демонстрационные данные'
                    : country.flags.svg,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _add(context),
                icon: const Icon(Icons.add),
                label: const Text('Добавить поездку'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _openMap(context),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Открыть карту'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _row(IconData icon, String title, String value) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(value.isEmpty ? 'Нет данных' : value),
  );
}
