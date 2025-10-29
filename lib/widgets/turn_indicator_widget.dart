import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:memorama/state/game_state.dart';

class TurnIndicatorWidget extends StatelessWidget {
  const TurnIndicatorWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final player = game.players.isNotEmpty ? game.players[game.currentPlayerIndex] : null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (player != null) ...[
          CircleAvatar(child: Text(player.name[0])),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(player.name, style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Score: ${player.score}'),
            ],
          )
        ]
      ],
    );
  }
}
