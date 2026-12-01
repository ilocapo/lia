import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:lia_core/lia_core.dart';

/// Four short segments showing where the person is: Quoi, Comment, Quand or
/// Départ, Vérifier. Reached segments are drawn in ink.
class GiveStepper extends StatelessWidget {
  const GiveStepper({super.key, required this.labels, required this.index});

  final List<String> labels;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: AppLocalizations.of(context).giveStepOf(index + 1, labels.length),
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: LiaMotion.of(context)
                        .d(const Duration(milliseconds: 280)),
                    curve: LiaCurves.out,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= index ? c.ink : c.line2,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LiaText.body(
                      size: 11,
                      weight: i == index ? 700 : 500,
                      color: i == index ? c.ink : c.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A "- 3 +" control. Both buttons keep the 48 px touch size.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
    this.lessLabel,
    this.moreLabel,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final String? lessLabel;
  final String? moreLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget button(
      String icon,
      String? label,
      VoidCallback? onTap, {
      bool plus = false,
    }) => Semantics(
      button: true,
      label: label,
      enabled: onTap != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Material(
            color: plus && onTap != null ? c.sun : c.soft,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox.square(
                dimension: 40,
                child: Center(
                  child: LiaIcon(
                    icon,
                    size: 18,
                    color: onTap == null ? c.line2 : (plus ? c.onSun : c.ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(
          LiaIconPaths.minus,
          lessLabel,
          value > min ? () => onChanged(value - 1) : null,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 28),
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: LiaText.mono(size: 17, weight: 700).copyWith(color: c.ink),
          ),
        ),
        button(
          LiaIconPaths.plus,
          moreLabel,
          value < max ? () => onChanged(value + 1) : null,
          plus: true,
        ),
      ],
    );
  }
}

/// A button with a dashed outline ("+ Proposer autre chose").
class DashedButton extends StatelessWidget {
  const DashedButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: CustomPaint(
        foregroundPainter: _DashedBorder(c.line2),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Center(
              child: Text(
                label,
                style: LiaText.body(size: 14, weight: 700, color: c.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(22)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// A line of the review: a small caps label, the value, a detail, "Modifier".
class ReviewRow extends StatelessWidget {
  const ReviewRow({
    super.key,
    required this.leading,
    required this.label,
    required this.value,
    this.detail,
    required this.onEdit,
    this.first = false,
  });

  final Widget leading;
  final String label;
  final String value;
  final String? detail;
  final VoidCallback onEdit;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: LiaText.body(
                    size: 11,
                    weight: 700,
                    color: c.muted,
                  ).copyWith(letterSpacing: 0.6),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: LiaText.body(size: 15, weight: 700, color: c.ink),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    style: LiaText.body(
                      size: 13,
                      height: 18 / 13,
                      color: c.muted,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: Text(l.giveEdit)),
        ],
      ),
    );
  }
}

/// A plain icon tile for the delivery modes.
class ModeTile extends StatelessWidget {
  const ModeTile(this.icon, {super.key, this.size = 48});

  final Widget icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Center(
        child: IconTheme(
          data: IconThemeData(color: c.ink, size: 24),
          child: icon,
        ),
      ),
    );
  }
}
