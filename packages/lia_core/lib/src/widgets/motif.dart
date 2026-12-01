import 'package:flutter/material.dart';

/// Background tone of the motif: cream (light app), mango, night (dark app).
enum MotifTone { creme, jaune, nuit }

/// "Très discret" behind text, "un peu plus présent" on banners and welcome.
enum MotifStrength { discret, present }

/// The motif (brand book, "Le motif"): the knot repeated very small and
/// offset, like a fabric, always tone on tone. Never behind small text.
class LiaMotif extends StatelessWidget {
  const LiaMotif({
    super.key,
    required this.child,
    this.tone,
    this.strength = MotifStrength.discret,
  });

  final Widget child;

  /// By default: cream in the light theme, night in the dark theme.
  final MotifTone? tone;
  final MotifStrength strength;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final t = tone ?? (dark ? MotifTone.nuit : MotifTone.creme);
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            'assets/brand/motif-${t.name}-${strength.name}.webp',
            package: 'lia_core',
          ),
          repeat: ImageRepeat.repeat,
          // The tiles are drawn at 3x.
          scale: 3,
          alignment: Alignment.topLeft,
        ),
      ),
      child: child,
    );
  }
}
