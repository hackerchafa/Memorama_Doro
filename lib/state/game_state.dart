import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:memorama/models/card_model.dart';
import 'package:memorama/models/game_mode_model.dart';
import 'package:memorama/models/player_model.dart';
import 'package:memorama/data/data_initializer.dart';

class GameState extends ChangeNotifier {
  final GameModeModel mode;
  final String themePrefix;
  late List<CardModel> cards;

  Timer? _globalTimer;
  Duration _globalRemaining = Duration.zero;

  Timer? _turnTimer;
  Duration _turnRemaining = Duration.zero;

  int currentPlayerIndex = 0;
  List<PlayerModel> players = [];

  // flip tracking
  CardModel? firstSelected;
  CardModel? secondSelected;

  // failure tracking for shuffle penalty
  final List<DateTime> _failTimestamps = [];
  final Map<String, List<DateTime>> _playerFailTimestamps = {};

  bool _isShuffling = false;
  bool get isShuffling => _isShuffling;

  final Random _rng = Random();

  GameState({required this.mode, required this.themePrefix, int twoPlayerCount = 2}) {
    cards = generateBoard(mode, themePrefix: themePrefix);
    if (mode.type == ModeType.twoPlayers) {
      players = List.generate(twoPlayerCount, (i) => PlayerModel(id: '$i', name: 'Player ${i + 1}'));
    } else {
      players = [PlayerModel(id: '0', name: 'Doro')];
    }

    // start timers immediately per README
    _startTimers();
  }

  void _startTimers() {
    if (mode.globalTimeLimit != null) {
      _globalRemaining = mode.globalTimeLimit!;
      _globalTimer?.cancel();
      _globalTimer = Timer.periodic(Duration(seconds: 1), (t) {
        if (_globalRemaining <= Duration.zero) {
          t.cancel();
          // game over by time
          notifyListeners();
          return;
        }
        _globalRemaining -= Duration(seconds: 1);
        notifyListeners();
      });
    }

    if (mode.perTurnLimit > Duration.zero) {
      _turnRemaining = mode.perTurnLimit;
      _turnTimer?.cancel();
      _turnTimer = Timer.periodic(Duration(seconds: 1), (t) {
        if (_turnRemaining <= Duration.zero) {
          _switchTurn();
          _turnRemaining = mode.perTurnLimit;
        } else {
          _turnRemaining -= Duration(seconds: 1);
        }
        notifyListeners();
      });
    }
  }

  Duration get globalRemaining => _globalRemaining;
  Duration get turnRemaining => _turnRemaining;

  void selectCard(CardModel card) {
    if (card.isMatched || card.isFlipped || _isShuffling) return;

    // If trap card selected: per README, does not end turn or count as match/fail
    if (card.isTrap) {
      // reveal briefly; UI should observe card.isFlipped change
      card.isFlipped = true;
      notifyListeners();
      Future.delayed(Duration(seconds: 1), () {
        card.isFlipped = false;
        notifyListeners();
      });
      return;
    }

    // Normal selection flow
    if (firstSelected == null) {
      firstSelected = card;
      card.isFlipped = true;
      // On first normal selection, trigger a brief trap reveal as distraction
      _triggerRandomTrapFlash();
      notifyListeners();
      return;
    }

    if (firstSelected != null && secondSelected == null && card.id != firstSelected!.id) {
      secondSelected = card;
      card.isFlipped = true;
      notifyListeners();

      // evaluate
      Future.delayed(Duration(milliseconds: 700), () {
        _evaluateSelection();
      });
    }
  }

  void _evaluateSelection() {
    if (firstSelected == null || secondSelected == null) return;

    final a = firstSelected!;
    final b = secondSelected!;

    if (a.value == b.value && !a.isTrap && !b.isTrap) {
      // match
      a.isMatched = true;
      b.isMatched = true;
      _currentPlayerAddScore();
      // keep the same player's turn; reset per-turn timer
      if (mode.perTurnLimit > Duration.zero) {
        _turnRemaining = mode.perTurnLimit;
      }
      _clearSelections();
      notifyListeners();
      return;
    }

    // mismatch: flip back after short delay
    _registerFailure();
    Future.delayed(Duration(milliseconds: 500), () {
      a.isFlipped = false;
      b.isFlipped = false;
      _clearSelections();
      // switch turn for two-player modes after a mismatch
      if (mode.type == ModeType.twoPlayers) {
        _switchTurn();
      }
      notifyListeners();
    });
  }

  void _clearSelections() {
    firstSelected = null;
    secondSelected = null;
  }

  void _currentPlayerAddScore([int delta = 1]) {
    if (players.isEmpty) return;
    players[currentPlayerIndex].score += delta;
  }

  void _switchTurn() {
    if (mode.perTurnLimit == Duration.zero) return;
    currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
    _turnRemaining = mode.perTurnLimit;
    notifyListeners();
  }

  void _registerFailure() {
    final now = DateTime.now();
    // global tracking preserved for non-two-player modes
    if (mode.type == ModeType.twoPlayers) {
      final pid = players.isNotEmpty ? players[currentPlayerIndex].id : '0';
      final list = _playerFailTimestamps.putIfAbsent(pid, () => []);
      list.add(now);
      list.removeWhere((t) => now.difference(t) > Duration(seconds: 15));
      if (list.length >= 3) {
        list.clear();
        _applyShufflePenalty();
      }
    } else {
      _failTimestamps.add(now);
      _failTimestamps.removeWhere((t) => now.difference(t) > Duration(seconds: 15));
      if (_failTimestamps.length >= 3) {
        _failTimestamps.clear();
        _applyShufflePenalty();
      }
    }
  }

  /// Shuffle only cards that are not matched. Animate via UI observing
  /// [isShuffling] to show a dimming/reveal overlay.
  void _applyShufflePenalty() async {
    _isShuffling = true;
    notifyListeners();

    // simulate dimming animation duration
    await Future.delayed(Duration(milliseconds: 600));

    final notMatched = cards.where((c) => !c.isMatched).toList();
    notMatched.shuffle(_rng);

    // write back shuffled positions preserving matched cards
    final newList = List<CardModel>.from(cards);
    int ni = 0;
    for (int i = 0; i < newList.length; i++) {
      if (!newList[i].isMatched) {
        newList[i] = notMatched[ni++];
      }
    }

    cards = newList;

    // simulate reveal animation duration
    await Future.delayed(Duration(milliseconds: 600));
    _isShuffling = false;
    notifyListeners();
  }

  void _triggerRandomTrapFlash() {
    // find a trap card that is not matched and not currently flipped
    final candidates = cards.where((c) => c.isTrap && !c.isMatched && !c.isFlipped).toList();
    if (candidates.isEmpty) return;
    final pick = candidates[_rng.nextInt(candidates.length)];
    pick.isFlipped = true;
    notifyListeners();
    Future.delayed(Duration(seconds: 1), () {
      pick.isFlipped = false;
      notifyListeners();
    });
  }

  void reset() {
    cards = generateBoard(mode, themePrefix: themePrefix);
    players.forEach((p) => p.score = 0);
    currentPlayerIndex = 0;
    _failTimestamps.clear();
    _startTimers();
    notifyListeners();
  }

  bool get isCompleted {
    // all matched
    final allMatched = cards.isNotEmpty && cards.every((c) => c.isMatched);
    // or global time ran out (if applicable)
    final timeUp = mode.globalTimeLimit != null && _globalRemaining <= Duration.zero;
    return allMatched || timeUp;
  }

  @override
  void dispose() {
    _globalTimer?.cancel();
    _turnTimer?.cancel();
    super.dispose();
  }
}
