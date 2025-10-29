import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:memorama/state/theme_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeState>();
    return Scaffold(
      appBar: AppBar(title: Text('Ajustes')),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text('Modo oscuro'),
            value: theme.isDark,
            onChanged: (v) => theme.toggle(),
          ),
        ],
      ),
    );
  }
}
