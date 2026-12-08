import 'package:flutter/material.dart';

class CountBadgeIcon extends StatelessWidget {
  const CountBadgeIcon({super.key, required this.count, required this.icon});

  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(icon),
    );
  }
}
