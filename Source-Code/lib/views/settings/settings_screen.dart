import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.palette_outlined),
            title: Text('Theme'),
            subtitle: Text('Material 3 System Default'),
          ),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('About FLASHA'),
            subtitle: Text('Version 1.0.0'),
          ),
        ],
      ),
    );
  }
}
