import 'package:flutter/material.dart';

final class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 72, this.semanticLabel = 'Bimo & Bilal'});

  final double height;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: semanticLabel,
        child: Image.asset('assets/branding/BB.jpg', height: height, width: height, fit: BoxFit.contain),
      );
}
