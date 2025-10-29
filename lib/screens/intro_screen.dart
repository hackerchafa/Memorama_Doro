import 'dart:async';

import 'package:flutter/material.dart';
import 'package:memorama/screens/home_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({Key? key}) : super(key: key);

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final List<String> _frames = [
    'assets/gifts/carga_1.gif',
    'assets/gifts/carga_2.gif',
    'assets/gifts/carga_3.gif',
    'assets/gifts/carga_4.gif',
    'assets/gifts/carga_5.gif',
  ];

  late final String _selectedFrame;
  int _repeatCount = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // select a single gift to show at startup and repeat it 3 times
    final rng = DateTime.now().millisecondsSinceEpoch;
    _selectedFrame = _frames[rng % _frames.length];
    _timer = Timer.periodic(Duration(milliseconds: 800), (t) {
      setState(() {
        _repeatCount++;
        if (_repeatCount >= 3) {
          t.cancel();
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => HomeScreen()));
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  final path = _selectedFrame;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Image.asset(path, fit: BoxFit.contain, width: 300, height: 300, errorBuilder: (c, e, s) => SizedBox.shrink()),
      ),
    );
  }
}
