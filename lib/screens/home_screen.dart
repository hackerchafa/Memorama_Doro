import 'package:flutter/material.dart';
import 'package:memorama/screens/mode_selection_screen.dart';
import 'package:memorama/screens/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Memorama - Doro'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SettingsScreen())),
          )
        ],
      ),
      body: Center(
        child: ElevatedButton(
          child: Text('Jugar'),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ModeSelectionScreen())),
        ),
      ),
    );
  }
}
