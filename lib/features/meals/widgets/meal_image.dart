import 'package:flutter/material.dart';

class MealImage extends StatelessWidget {
  const MealImage({super.key, required this.url, this.size});

  final String? url;

  final double? size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: size,
      height: size,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, color: scheme.outline),
    );
    final link = url;
    if (link == null) return placeholder;
    return Image.network(
      link,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
