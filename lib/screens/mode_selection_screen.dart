import 'intro_screen.dart';
import 'package:flutter/material.dart';
import 'package:memorama/models/game_mode_model.dart';
import 'package:memorama/screens/game_screen.dart';

class ModeSelectionScreen extends StatelessWidget {
  const ModeSelectionScreen({Key? key}) : super(key: key);

  void _open(BuildContext ctx, ModeType type, Difficulty diff) {
    final mode = (type == ModeType.solo)
        ? GameModeModel.solo(diff)
        : (type == ModeType.twoPlayers ? GameModeModel.twoPlayers(diff) : GameModeModel.trap(diff));
    // navigate directly to game (intro runs at app startup)
    Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => GameScreen(mode: mode)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Seleccionar modo')),
      body: ListView(
        children: [
          ListTile(title: Text('1 Jugador - Fácil'), onTap: () => _open(context, ModeType.solo, Difficulty.easy)),
          ListTile(title: Text('1 Jugador - Normal'), onTap: () => _open(context, ModeType.solo, Difficulty.normal)),
          ListTile(title: Text('1 Jugador - Difícil'), onTap: () => _open(context, ModeType.solo, Difficulty.hard)),

          Divider(),

          ListTile(title: Text('2 Jugadores - Fácil'), onTap: () => _open(context, ModeType.twoPlayers, Difficulty.easy)),
          ListTile(title: Text('2 Jugadores - Normal'), onTap: () => _open(context, ModeType.twoPlayers, Difficulty.normal)),
          ListTile(title: Text('2 Jugadores - Difícil'), onTap: () => _open(context, ModeType.twoPlayers, Difficulty.hard)),

          Divider(),

          ListTile(title: Text('Modo Trampa - Fácil'), onTap: () => _open(context, ModeType.trap, Difficulty.easy)),
          ListTile(title: Text('Modo Trampa - Normal'), onTap: () => _open(context, ModeType.trap, Difficulty.normal)),
          ListTile(title: Text('Modo Trampa - Difícil'), onTap: () => _open(context, ModeType.trap, Difficulty.hard)),
        ],
      ),
    );
  }
}
