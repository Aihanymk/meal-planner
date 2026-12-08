import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../auth/auth_model.dart';
import '../meals/meals_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthModel>();
    final yes = await confirm(
      context,
      title: 'Sign out?',
      message: 'Your week stays on the server; you will need to sign in again.',
      yes: 'Sign out',
    );
    if (yes) await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final categories = context.select((MealsModel m) => m.categories);
    final current = settings.defaultCategory;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String?>(
              initialValue: categories.contains(current) ? current : null,
              decoration: const InputDecoration(
                labelText: 'Category to open with',
              ),
              items: [
                const DropdownMenuItem<String?>(child: Text('Any')),
                for (final c in categories)
                  DropdownMenuItem<String?>(value: c, child: Text(c)),
              ],
              onChanged: settings.setDefaultCategory,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
