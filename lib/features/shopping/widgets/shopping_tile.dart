import 'package:flutter/material.dart';

import '../shopping_item.dart';

class ShoppingTile extends StatelessWidget {
  const ShoppingTile({
    super.key,
    required this.item,
    required this.ticked,
    required this.onTap,
  });

  final ShoppingItem item;
  final bool ticked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    return CheckboxListTile(
      value: ticked,
      onChanged: (_) => onTap(),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        item.name,
        style: ticked
            ? TextStyle(decoration: TextDecoration.lineThrough, color: outline)
            : null,
      ),
      subtitle: Text(item.uses.join('\n')),
    );
  }
}
