import 'package:flutter/material.dart';
import 'package:memorama/models/card_model.dart';

typedef OnCardTap = void Function(CardModel card);

class CardWidget extends StatefulWidget {
  final CardModel card;
  final OnCardTap onTap;

  const CardWidget({Key? key, required this.card, required this.onTap}) : super(key: key);

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: Duration(milliseconds: 350));
    if (widget.card.isFlipped) _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant CardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.card.isFlipped && !_ctrl.isCompleted) {
      _ctrl.forward();
    } else if (!widget.card.isFlipped && _ctrl.isCompleted) {
      _ctrl.reverse();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onTap(widget.card),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          final angle = _ctrl.value * 3.1416; // 0..pi
          final isFront = _ctrl.value > 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(angle),
            child: Container(
              margin: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: widget.card.isMatched ? Colors.grey[300] : Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 2))],
              ),
              child: isFront ? _buildFront() : _buildBack(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBack() => Center(child: Icon(Icons.help_outline, size: 28, color: Colors.blueGrey));

  Widget _buildFront() {
    if (widget.card.imagePath.isEmpty) return Center(child: Text(widget.card.value));
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(widget.card.imagePath, fit: BoxFit.cover, errorBuilder: (c, e, s) => Center(child: Text('No image'))),
    );
  }
}
