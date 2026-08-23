import 'package:flutter/material.dart';

class ChautariLogo extends StatelessWidget {
  const ChautariLogo({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'lib/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Chautari logo',
    );
  }
}
