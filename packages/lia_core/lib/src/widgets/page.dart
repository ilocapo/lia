import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/lia_colors.dart';
import '../theme/lia_motion.dart';
import '../theme/lia_text.dart';
import 'brand_icon.dart';
import 'lia_icon.dart';

/// Standard screen of the prototype (`page()`): back button and context line,
/// big title, subtitle, scrolling body, and an action bar at the bottom.
class LiaPage extends StatelessWidget {
  const LiaPage({
    super.key,
    this.title,
    this.subtitle,
    this.contextLabel,
    this.showBack = true,
    this.onBack,
    this.trailing,
    required this.body,
    this.bottomBar,
    this.gap = 20,
  });

  final String? title;
  final String? subtitle;
  final String? contextLabel;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final List<Widget> body;
  final Widget? bottomBar;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.colors;
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      body: SafeArea(
        bottom: bottomBar == null,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            if (showBack && (canPop || onBack != null) ||
                contextLabel != null ||
                trailing != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    if (showBack && (canPop || onBack != null)) ...[
                      LiaIconButton(
                        icon: LiaIconPaths.back,
                        tooltip: AppLocalizations.of(context).back,
                        onPressed:
                            onBack ?? () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        contextLabel ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: LiaText.body(size: 14, color: c.muted),
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
            if (title != null)
              Semantics(
                header: true,
                child: Text(title!, style: theme.textTheme.headlineLarge),
              ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, style: theme.textTheme.bodySmall),
            ],
            if (title != null || subtitle != null) SizedBox(height: gap + 4),
            for (var i = 0; i < body.length; i++) ...[
              if (i > 0) SizedBox(height: gap),
              body[i],
            ],
          ],
        ),
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Round icon button with a thin border (prototype `.iconbtn`), 48 px target.
class LiaIconButton extends StatelessWidget {
  const LiaIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = false,
    this.brand = false,
  });

  final String icon;

  /// [icon] is a brand icon ([LiaBrandIcons]) instead of a Phosphor one.
  final bool brand;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Small sun dot: something unread.
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: SizedBox.square(
          dimension: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Material(
                color: c.card,
                shape: CircleBorder(side: BorderSide(color: c.line)),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPressed,
                  child: SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: brand
                          ? LiaBrandIcon(icon, size: 22, color: c.ink)
                          : LiaIcon(icon, size: 20, color: c.ink),
                    ),
                  ),
                ),
              ),
              if (badge)
                Positioned(
                  right: 10,
                  top: 10,
                  child: UnreadDot(color: c.sun, border: c.ink),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class UnreadDot extends StatelessWidget {
  const UnreadDot({super.key, required this.color, required this.border});

  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: border, width: 1.5),
    ),
  );
}

/// Bottom action bar with one main button (prototype `bar()`).
class LiaBottomBar extends StatelessWidget {
  const LiaBottomBar({
    super.key,
    required this.child,
    this.secondary,
    this.meta,
  });

  final Widget child;
  final Widget? secondary;
  final Widget? meta;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (meta != null) ...[meta!, const SizedBox(height: 8)],
          child,
          if (secondary != null) ...[const SizedBox(height: 6), secondary!],
        ],
      ),
    );
  }
}

/// Main button that shows a small spinner while [busy].
class LiaButton extends StatelessWidget {
  const LiaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.style,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: style,
      onPressed: busy ? null : onPressed,
      child: AnimatedSwitcher(
        duration: LiaMotion.of(context).d(const Duration(milliseconds: 200)),
        child: busy
            ? SizedBox.square(
                key: const ValueKey('busy'),
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              )
            : Text(
                label,
                key: const ValueKey('label'),
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}

/// Soft tip box with an icon (prototype `tip()`).
class TipBox extends StatelessWidget {
  const TipBox({super.key, required this.text, this.icon = LiaIconPaths.info});

  final String text;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiaIcon(icon, size: 18, color: c.ink),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: LiaText.body(size: 14, height: 20 / 14, color: c.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// A card-like row with a check box (prototype `check()` rows).
class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      checked: value,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: LiaMotion.of(context).d(LiaDurations.press),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: value ? c.ink : c.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: value ? c.ink : c.line2,
                      width: 1.5,
                    ),
                  ),
                  child: value
                      ? Center(
                          child: LiaIcon(
                            LiaIconPaths.check,
                            size: 14,
                            color: c.paper,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: LiaText.body(
                      size: 15,
                      height: 21 / 15,
                      color: c.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Settings-style row with a title, a hint and a switch (prototype `lrow` + `sw`).
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          title,
          style: LiaText.body(size: 15, weight: 600, color: c.ink),
        ),
        subtitle: subtitle == null
            ? null
            : Text(subtitle!, style: LiaText.body(size: 13, color: c.muted)),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: c.ink,
          activeThumbColor: c.paper,
          inactiveTrackColor: c.soft,
          inactiveThumbColor: c.line2,
          trackOutlineColor: WidgetStatePropertyAll(c.line2),
        ),
        onTap: () => onChanged(!value),
      ),
    );
  }
}

/// A group of rows in a card, separated by thin lines (prototype `.lgroup`).
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // A Material (not a decorated box) so the rows' tap effect shows.
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(height: 1, indent: 16, endIndent: 16, color: c.line),
            children[i],
          ],
        ],
      ),
    );
  }
}
