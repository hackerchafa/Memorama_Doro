import 'dart:math';

import 'package:memorama/models/card_model.dart';
import 'package:memorama/models/game_mode_model.dart';
import 'package:memorama/data/trap_data.dart';

/// Helper that generates a shuffled board given the mode and the user's
/// provided images under assets/images/
List<CardModel> generateBoard(GameModeModel mode, {required String themePrefix}) {
  final total = mode.rows * mode.cols;
  final isTrapMode = mode.type == ModeType.trap;
  final pairs = total ~/ 2;
  final List<CardModel> cards = [];
  final rng = Random();

  // Normal card assets: build a pool of available doro images and pick a
  // random subset for this board so each new game uses different images.
  const availableDoroCount = 61; // adjust if you have a different total
  final allDoros = List<int>.generate(availableDoroCount, (i) => i + 1);
  allDoros.shuffle(rng);
  final chosen = allDoros.take(pairs).toList();
  for (int i = 0; i < chosen.length; i++) {
    final index = chosen[i];
    final value = 'card_${(i + 1).toString()}';
    final image = 'assets/images/doro$index.jpg';
    final a = CardModel(id: '${i}_a', value: value, imagePath: image);
    final b = CardModel(id: '${i}_b', value: value, imagePath: image);
    cards.addAll([a, b]);
  }

  // If trap mode, replace a random subset of pairs with traps or insert traps
  if (isTrapMode) {
    // select 6..8 trap images
    final trapCount = 6 + rng.nextInt(3); // 6..8
    final selected = <String>[];
    final pool = List<String>.from(doroTrapPool);
    pool.shuffle(rng);
    selected.addAll(pool.take(trapCount));

    // convert first N pairs into traps (mark both cards of a pair as traps with different trap images)
    for (int t = 0; t < trapCount && t < cards.length ~/ 2; t++) {
      final idx = t * 2;
      // set both in that pair to be trap cards (but keep value unique)
      cards[idx] = CardModel(id: cards[idx].id, value: 'trap_$t', imagePath: selected[t], isTrap: true);
      cards[idx + 1] = CardModel(id: cards[idx + 1].id, value: 'trap_$t', imagePath: selected[t], isTrap: true);
    }
  }

  cards.shuffle(rng);
  // If trap mode, convert a subset of pairs by replacing ONE card from each
  // selected pair with a trap card (trap appears only once). This means the
  // mate of that card becomes an unmatched normal card (intended as filler).
  if (isTrapMode) {
    final trapCount = 6 + rng.nextInt(3); // 6..8
    final selectedTrapImages = <String>[];
    final pool = List<String>.from(doroTrapPool);
    pool.shuffle(rng);
    selectedTrapImages.addAll(pool.take(trapCount));

    // pick unique pair indices to modify
    final pairCount = pairs;
    final selectedPairIndices = <int>{};
    while (selectedPairIndices.length < trapCount && selectedPairIndices.length < pairCount) {
      selectedPairIndices.add(rng.nextInt(pairCount));
    }

    var tIndex = 0;
    for (final pidx in selectedPairIndices) {
      // find two indices in cards that belong to this pair (value matching)
      final pairValue = 'card_${(pidx + 1).toString()}';
      final indices = <int>[];
      for (int i = 0; i < cards.length; i++) {
        if (cards[i].value == pairValue && !cards[i].isTrap) indices.add(i);
      }
      if (indices.isEmpty) continue;
      final pickIndex = indices[rng.nextInt(indices.length)];
      // replace this card with a trap singleton
      cards[pickIndex] = CardModel(id: 'trap_${tIndex}_${cards[pickIndex].id}', value: 'trap_${tIndex}', imagePath: selectedTrapImages[tIndex % selectedTrapImages.length], isTrap: true);
      tIndex++;
    }
  }

  cards.shuffle(rng);
  return cards;
}

