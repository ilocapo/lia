import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';

/// Explains notifications before the system prompt (one chance only), with two
/// optional boxes, both off by default (GDPR). The real push permission is
/// requested in phase 11, once Firebase is set up.
class NotificationsPermissionScreen extends ConsumerStatefulWidget {
  const NotificationsPermissionScreen({super.key});

  @override
  ConsumerState<NotificationsPermissionScreen> createState() =>
      _NotificationsPermissionScreenState();
}

class _NotificationsPermissionScreenState
    extends ConsumerState<NotificationsPermissionScreen>
    with SingleTickerProviderStateMixin {
  late final _bell = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _news = false;
  bool _stats = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!LiaMotion.of(context).reduce &&
        !_bell.isAnimating &&
        _bell.value == 0) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) _bell.forward();
      });
    }
  }

  @override
  void dispose() {
    _bell.dispose();
    super.dispose();
  }

  Future<void> _done({required bool allow}) async {
    setState(() => _busy = true);
    try {
      await ref.read(profileProvider.notifier).save({
        'consent_news_email': _news,
        'consent_analytics': _stats,
        'notify_push': allow,
      });
    } catch (_) {
      // Consents can be changed later in Settings; do not block the way in.
    }
    ref.read(entryStateProvider.notifier).notificationsDone();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final theme = Theme.of(context);
    return LiaPage(
      showBack: false,
      body: [
        Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 18),
            child: AnimatedBuilder(
              animation: _bell,
              builder: (context, child) {
                // Swings: 0 → 14° → -11° → 7° → -3° → 0.
                const keys = [0.0, 14.0, -11.0, 7.0, -3.0, 0.0];
                final t =
                    Curves.easeOut.transform(_bell.value) * (keys.length - 1);
                final i = t.floor().clamp(0, keys.length - 2);
                final deg = keys[i] + (keys[i + 1] - keys[i]) * (t - i);
                return Transform.rotate(
                  angle: deg * math.pi / 180,
                  alignment: const Alignment(0, -0.76),
                  child: child,
                );
              },
              child: LiaIcon(LiaIconPaths.bell, size: 84, color: c.ink),
            ),
          ),
        ),
        Column(
          children: [
            Semantics(
              header: true,
              child: Text(
                l.notifTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.notifBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        RowGroup(
          children: [
            SwitchRow(
              title: l.notifNewsTitle,
              subtitle: l.notifNewsSub,
              value: _news,
              onChanged: (v) => setState(() => _news = v),
            ),
            SwitchRow(
              title: l.notifStatsTitle,
              subtitle: l.notifStatsSub,
              value: _stats,
              onChanged: (v) => setState(() => _stats = v),
            ),
          ],
        ),
      ],
      bottomBar: LiaBottomBar(
        secondary: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: c.ink,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: _busy ? null : () => _done(allow: false),
          child: Text(l.notifLater),
        ),
        child: LiaButton(
          label: l.notifAllow,
          busy: _busy,
          onPressed: () => _done(allow: true),
        ),
      ),
    );
  }
}
