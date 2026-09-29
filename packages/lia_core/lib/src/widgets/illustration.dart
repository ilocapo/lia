import 'package:flutter/material.dart';

import '../theme/lia_colors.dart';

/// Illustrations extracted from the prototype (`IMG`), in assets/illustrations.
enum LiaIllustration {
  cahier,
  sandales,
  cartable,
  mains,
  etiquette,
  valise,
  hygiene,
  numerique,
  savoir;

  String get asset => 'assets/illustrations/$name.webp';
}

/// An illustration on its light "plate" background (prototype `plate()`).
class IllustrationPlate extends StatelessWidget {
  const IllustrationPlate(
    this.illustration, {
    super.key,
    this.size = 56,
    this.radius = 18,
  });

  final LiaIllustration illustration;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: context.colors.plate,
          borderRadius: BorderRadius.circular(radius),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          illustration.asset,
          package: 'lia_core',
          fit: BoxFit.contain,
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        ),
      ),
    );
  }
}
