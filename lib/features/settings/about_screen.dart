import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  static const hosts = Env.useFakes
      ? 'fakes, no network'
      : '${Env.mealsHost}${Env.mealsPath}\n${Env.plansHost}${Env.plansPath}\n${Env.authHost}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                title: Text('$version · $mode · ${Env.name}'),
                subtitle: const Text('This build'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.tag),
                title: const Text('Version'),
                subtitle: Text(version),
              ),
              const ListTile(
                leading: Icon(Icons.build_outlined),
                title: Text('Build mode'),
                subtitle: Text(mode),
              ),
              const ListTile(
                leading: Icon(Icons.layers_outlined),
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              const ListTile(
                leading: Icon(Icons.dns_outlined),
                title: Text('Hosts'),
                subtitle: Text(hosts),
              ),
              const ListTile(
                leading: Icon(Icons.restaurant_menu),
                title: Text('Recipes'),
                subtitle: Text('TheMealDB (themealdb.com), free test key'),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Meal Planner',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
