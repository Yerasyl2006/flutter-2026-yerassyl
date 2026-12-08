import 'package:flutter/material.dart';
import '../models/show_item.dart';

class ShowPoster extends StatelessWidget {
  const ShowPoster(this.show, {super.key, this.width = 76, this.height = 104});
  final ShowItem show;
  final double width, height;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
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
  Widget _placeholder(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: const Center(child: Icon(Icons.movie_outlined, size: 34)),
  );
}
