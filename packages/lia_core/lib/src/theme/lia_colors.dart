import 'package:flutter/material.dart';

/// Design tokens of the Lia brand book v2 (docs/MARQUE.md, kit `tokens.json`).
///
/// `sun` ("mangue") is the signature: actions and landmarks, not everywhere.
/// Never yellow text on cream: use `link` ("ocre") for coloured text.
@immutable
class LiaColors extends ThemeExtension<LiaColors> {
  const LiaColors({
    required this.paper,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.line2,
    required this.soft,
    required this.plate,
    required this.sun,
    required this.link,
    required this.onSun,
    required this.night,
    required this.night2,
    required this.onNight,
    required this.onNight2,
    required this.ok,
    required this.err,
  });

  final Color paper;
  final Color card;
  final Color ink;
  final Color muted;
  final Color line;
  final Color line2;
  final Color soft;

  /// Background behind illustrations. Stays light in dark mode, like the prototype.
  final Color plate;
  final Color sun;

  /// Coloured text and the active tab: "ocre" on light, mango on dark (AA).
  final Color link;

  /// Text on `sun`: always the light-theme ink, in both themes.
  final Color onSun;
  final Color night;
  final Color night2;
  final Color onNight;
  final Color onNight2;
  final Color ok;
  final Color err;

  /// The logo's colour on the app background: night brown on light, mango on
  /// dark (brand book, "Contrastes"). On a mango background, use `onSun`.
  Color get logo => paper.computeLuminance() < 0.5 ? sun : ink;

  static const light = LiaColors(
    // Page background: white (team decision of 2026-12-01, see docs/DECISIONS.md);
    // the brand book's cream is kept for the motif and special moments.
    paper: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF1F1B16), // brun nuit
    muted: Color(0xFF6B6252), // gris chaud
    line: Color(0xFFE8DFCB), // sable
    line2: Color(0xFFD5C8AA),
    soft: Color(0xFFF1EAD8),
    plate: Color(0xFFEFE7D3),
    sun: Color(0xFFF5B02E), // mangue
    link: Color(0xFF8A5A00), // ocre
    onSun: Color(0xFF1F1B16),
    night: Color(0xFF1F1B16),
    night2: Color(0xFF26211A),
    onNight: Color(0xFFFBF6EA),
    onNight2: Color(0xFFCFC6B2),
    ok: Color(0xFF2E7D5B), // vert espoir
    err: Color(0xFFBF4126), // terre cuite
  );

  /// `ok` and `err` are lightened in dark mode so status text keeps an AA
  /// contrast on the dark paper.
  static const dark = LiaColors(
    paper: Color(0xFF17140F), // nuit sombre
    card: Color(0xFF26211A),
    ink: Color(0xFFFBF6EA),
    muted: Color(0xFFB9AF9A),
    line: Color(0xFF3A3328),
    line2: Color(0xFF4C4435),
    soft: Color(0xFF2E281F),
    plate: Color(0xFFE8DFCB),
    sun: Color(0xFFF5B02E),
    link: Color(0xFFF5B02E),
    onSun: Color(0xFF1F1B16),
    night: Color(0xFF26211A),
    night2: Color(0xFF332C21),
    onNight: Color(0xFFFBF6EA),
    onNight2: Color(0xFFB9AF9A),
    ok: Color(0xFF6CC49A),
    err: Color(0xFFF0A08E),
  );

  @override
  LiaColors copyWith({
    Color? paper,
    Color? card,
    Color? ink,
    Color? muted,
    Color? line,
    Color? line2,
    Color? soft,
    Color? plate,
    Color? sun,
    Color? link,
    Color? onSun,
    Color? night,
    Color? night2,
    Color? onNight,
    Color? onNight2,
    Color? ok,
    Color? err,
  }) {
    return LiaColors(
      paper: paper ?? this.paper,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      line2: line2 ?? this.line2,
      soft: soft ?? this.soft,
      plate: plate ?? this.plate,
      sun: sun ?? this.sun,
      link: link ?? this.link,
      onSun: onSun ?? this.onSun,
      night: night ?? this.night,
      night2: night2 ?? this.night2,
      onNight: onNight ?? this.onNight,
      onNight2: onNight2 ?? this.onNight2,
      ok: ok ?? this.ok,
      err: err ?? this.err,
    );
  }

  @override
  LiaColors lerp(LiaColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return LiaColors(
      paper: l(paper, other.paper),
      card: l(card, other.card),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      line: l(line, other.line),
      line2: l(line2, other.line2),
      soft: l(soft, other.soft),
      plate: l(plate, other.plate),
      sun: l(sun, other.sun),
      link: l(link, other.link),
      onSun: l(onSun, other.onSun),
      night: l(night, other.night),
      night2: l(night2, other.night2),
      onNight: l(onNight, other.onNight),
      onNight2: l(onNight2, other.onNight2),
      ok: l(ok, other.ok),
      err: l(err, other.err),
    );
  }
}

extension LiaColorsContext on BuildContext {
  LiaColors get colors => Theme.of(this).extension<LiaColors>()!;
}
