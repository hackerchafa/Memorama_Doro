import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:memorama/models/game_mode_model.dart';
import 'package:memorama/state/game_state.dart';
import 'package:memorama/widgets/card_widget.dart';
import 'package:memorama/widgets/timer_widget.dart';
import 'package:memorama/widgets/turn_indicator_widget.dart';

class GameScreen extends StatefulWidget {
  final GameModeModel mode;

  const GameScreen({Key? key, required this.mode}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _dialogShown = false;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GameState>(
      create: (_) => GameState(mode: widget.mode, themePrefix: 'doro'),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Memorama - Juego'),
          actions: [
            IconButton(
              icon: Icon(Icons.settings),
              onPressed: () => Navigator.of(context).pushNamed('/settings'),
            )
          ],
        ),
        body: Consumer<GameState>(builder: (context, game, _) {
          // show win dialog when completed
          if (game.isCompleted && !_dialogShown) {
            _dialogShown = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showEndDialog(context, game);
            });
          }

          return Column(
            children: [
              SizedBox(height: 12),
              TimerWidget(),
              SizedBox(height: 12),
              TurnIndicatorWidget(),
              SizedBox(height: 12),
              Expanded(child: _Board()),
            ],
          );
        }),
      ),
    );
  }

  void _showEndDialog(BuildContext context, GameState game) {
    final allMatched = game.cards.isNotEmpty && game.cards.every((c) => c.isMatched);
    final title = allMatched ? '¡Has ganado!' : 'Fin del tiempo';

    String content;
    if (game.players.length > 1) {
      final p = game.players;
      content = p.map((pl) => '${pl.name}: ${pl.score}').join('\n');
    } else {
      content = 'Puntaje: ${game.players.isNotEmpty ? game.players.first.score : 0}';
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(onPressed: () {
            // restart
            game.reset();
            setState(() { _dialogShown = false; });
            Navigator.of(ctx).pop();
          }, child: Text('Volver a jugar')),
          TextButton(onPressed: () {
            Navigator.of(ctx).popUntil((route) => route.isFirst);
          }, child: Text('Menu')),
        ],
      ),
    );
  }
}

class _Board extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final cols = game.mode.cols;
    return Stack(
      children: [
        GridView.count(
          padding: EdgeInsets.all(12),
          crossAxisCount: cols,
          childAspectRatio: 0.8,
          children: game.cards.map((c) => CardWidget(card: c, onTap: (card) => game.selectCard(card))).toList(),
        ),
        if (game.isShuffling)
          Positioned.fill(
            child: Container(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}
