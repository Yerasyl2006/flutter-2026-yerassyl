import 'package:flutter/material.dart';
import '../models/show_item.dart';

class ShowPoster extends StatelessWidget {
  const ShowPoster(this.show, {super.key, this.width = 88, this.height = 120});
  final ShowItem show;
  final double width, height;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(
      width: width,
      height: height,
      child:
          show.image == null
              ? _placeholder(context)
              : Image.network(
                show.image ?? '',
                fit: BoxFit.cover,
                errorBuilder: (_, error, stack) => _placeholder(context),
              ),
    ),
  );
  Widget _placeholder(BuildContext context) {
    const palettes = [
      [Color(0xff263D67), Color(0xff5C83A1)],
      [Color(0xff40305C), Color(0xff9C779B)],
      [Color(0xff184846), Color(0xff639D8C)],
      [Color(0xff704833), Color(0xffC39D72)],
    ];
    final colors = palettes[show.id % palettes.length];
    return Semantics(
      label: 'Постер: ${show.name}',
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -14,
              bottom: -14,
              child: Icon(
                Icons.local_movies_outlined,
                size: 98,
                color: Colors.white.withValues(alpha: .10),
              ),
            ),
            const Positioned(
              left: 12,
              top: 12,
              child: Icon(
                Icons.play_circle_outline,
                color: Color(0xffE6EAF4),
                size: 20,
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              child: Text(
                show.name.isEmpty ? 'C' : show.name.substring(0, 1),
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
