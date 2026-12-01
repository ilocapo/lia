import 'package:flutter/material.dart';

import '../theme/lia_colors.dart';

/// The object illustrations of the brand kit (`svg/objets`, `svg/illustrations`),
/// drawn in mango, night brown and cream. Sources: assets/illustrations/src.
enum LiaIllustration {
  ballon('ballon'),
  cahier('cahier'),
  cartable('cartable'),
  colis('colis'),
  couverture('couverture'),
  etiquette('etiquette'),
  jeu('jeu'),
  lingeSavon('linge-savon'),
  livre('livre'),
  lunettes('lunettes'),
  ordinateur('ordinateur'),
  sandales('sandales'),
  tShirt('t-shirt'),
  trousse('trousse'),
  valise('valise'),

  /// The same objects with the thread tied in an infinity (the link).
  lienCahier('lien-cahier'),
  lienCartable('lien-cartable'),
  lienColis('lien-colis');

  const LiaIllustration(this.file);

  final String file;

  String get asset => 'assets/illustrations/$file.webp';

  /// Names stored in the database ("cahier", "hygiene", "savoir"…). Names from
  /// before the brand kit keep working and point to the closest new drawing.
  static LiaIllustration fromName(String? name, {LiaIllustration? orElse}) {
    const aliases = {
      'hygiene': lingeSavon,
      'numerique': ordinateur,
      'savoir': livre,
      'mains': lienColis,
    };
    if (name == null) return orElse ?? cahier;
    final key = name.trim();
    for (final v in values) {
      if (v.name == key || v.file == key) return v;
    }
    return aliases[key] ?? orElse ?? cahier;
  }
}

/// One of the five panels of the guide (`svg/etapes/guide-5-etapes.svg`): the
/// thread runs from one panel to the next. [step] is 1 to 5.
class GuidePanel extends StatelessWidget {
  const GuidePanel(this.step, {super.key, this.height = 200});

  final int step;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        'assets/illustrations/guide-$step.webp',
        package: 'lia_core',
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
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

/// An object drawn straight on the page, a little off-square, like something
/// put down on a table. No tile behind it: that is what makes lists look alike.
class LiaObject extends StatelessWidget {
  const LiaObject(
    this.illustration, {
    super.key,
    this.size = 56,
    this.angle = 0,
  });

  final LiaIllustration illustration;

  /// Height and width of the box the drawing fits in.
  final double size;

  /// In radians; a few hundredths is enough.
  final double angle;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Transform.rotate(
          angle: angle,
          child: Image.asset(
            illustration.asset,
            package: 'lia_core',
            fit: BoxFit.contain,
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          ),
        ),
      ),
    );
  }
}
