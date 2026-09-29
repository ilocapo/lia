import 'package:flutter/material.dart';

/// Design tokens from the prototype (`:root` variables in docs/lia-prototype.html).
///
/// `sun` is the only bright colour and is reserved for the gesture (helping).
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

  /// Text on `sun`: always the light-theme ink, in both themes.
  final Color onSun;
  final Color night;
  final Color night2;
  final Color onNight;
  final Color onNight2;
  final Color ok;
  final Color err;

  static const light = LiaColors(
    paper: Color(0xFFF4F4F0),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF141816),
    muted: Color(0xFF5E645F),
    line: Color(0xFFDCDCD5),
    line2: Color(0xFFC9C9C2),
    soft: Color(0xFFE8E8E2),
    plate: Color(0xFFEDECE6),
    sun: Color(0xFFFFC21A),
    onSun: Color(0xFF141816),
    night: Color(0xFF141816),
    night2: Color(0xFF262B28),
    onNight: Color(0xFFF4F4F0),
    onNight2: Color(0xFFB8BDB9),
    ok: Color(0xFF2E7D5B),
    err: Color(0xFFB3261E),
  );

  /// `ok` and `err` are lightened in dark mode (prototype values) so status
  /// text keeps an AA contrast on the dark paper.
  static const dark = LiaColors(
    paper: Color(0xFF111412),
    card: Color(0xFF1A1E1B),
    ink: Color(0xFFECEDE7),
    muted: Color(0xFFA3A9A4),
    line: Color(0xFF2B302D),
    line2: Color(0xFF3A403C),
    soft: Color(0xFF222724),
    plate: Color(0xFFE6E5DE),
    sun: Color(0xFFFFC21A),
    onSun: Color(0xFF141816),
    night: Color(0xFF1E2320),
    night2: Color(0xFF2B312D),
    onNight: Color(0xFFECEDE7),
    onNight2: Color(0xFFA3A9A4),
    ok: Color(0xFF6CC49A),
    err: Color(0xFFF2A097),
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
