class CardModel {
  final String id;
  final String value;
  final String imagePath;
  bool isFlipped;
  bool isMatched;
  final bool isTrap;

  CardModel({
    required this.id,
    required this.value,
    required this.imagePath,
    this.isFlipped = false,
    this.isMatched = false,
    this.isTrap = false,
  });

  CardModel copyWith({
    String? id,
    String? value,
    String? imagePath,
    bool? isFlipped,
    bool? isMatched,
    bool? isTrap,
  }) {
    return CardModel(
      id: id ?? this.id,
      value: value ?? this.value,
      imagePath: imagePath ?? this.imagePath,
      isFlipped: isFlipped ?? this.isFlipped,
      isMatched: isMatched ?? this.isMatched,
      isTrap: isTrap ?? this.isTrap,
    );
  }
}
