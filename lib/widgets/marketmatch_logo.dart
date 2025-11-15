import 'package:flutter/material.dart';

class MarketMatchLogo extends StatelessWidget {
  final double size;

  const MarketMatchLogo({
    super.key,
    this.size = 96,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.asset(
          'assets/images/logo.png', // make sure this matches pubspec.yaml
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
