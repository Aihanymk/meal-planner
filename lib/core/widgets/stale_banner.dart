import 'package:flutter/material.dart';

import '../time_ago.dart';

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, this.savedAt, required this.onRetry});

  final DateTime? savedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final at = savedAt;
    final text = at == null
        ? 'Saved data · no connection'
        : 'Saved ${timeAgo(at, DateTime.now())} · no connection';
    return Material(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(Icons.cloud_off, size: 18, color: scheme.onSecondaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
