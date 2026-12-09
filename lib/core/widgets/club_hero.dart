import 'package:flutter/material.dart';

class ClubHero extends StatelessWidget {
  const ClubHero({
    super.key,
    required this.label,
    required this.title,
    required this.subtitle,
    this.action,
  });
  final String label, title, subtitle;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff24366F), Color(0xff6550AD)],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -.7,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xffE0E3F7), height: 1.5),
        ),
        if (action != null) ...[const SizedBox(height: 18), action as Widget],
      ],
    ),
  );
  Widget _label() => Row(
    children: [
      const Icon(
        Icons.local_movies_outlined,
        color: Color(0xffC9D3FF),
        size: 20,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xffDBE0FF),
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
          ),
        ),
      ),
    ],
  );
}
