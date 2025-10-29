import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:memorama/state/game_state.dart';

class TimerWidget extends StatelessWidget {
  const TimerWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final global = game.globalRemaining;
    final turn = game.turnRemaining;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (game.mode.globalTimeLimit != null) ...[
          _timeBox('Global', global),
          SizedBox(width: 12),
        ],
        if (game.mode.perTurnLimit > Duration.zero) _timeBox('Turn', turn),
      ],
    );
  }

  Widget _timeBox(String label, Duration d) {
    final s = d.inSeconds;
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.black54)),
        SizedBox(height: 4),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(6)),
          child: Text('$s s', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        )
      ],
    );
  }
}
