import 'package:flutter/material.dart';
import 'package:lia_core/lia_core.dart';

/// One line of the tracking list under "Le lien est fait".
class LinkStep {
  const LinkStep({required this.title, this.detail, this.done = false});

  final String title;
  final String? detail;
  final bool done;
}

/// "Le lien est fait." (brand book, "Écrans clés"): the knot draws itself in
/// green in 1.2 s, a thank-you, and where the gift is on its way. With
/// "reduce motion", the logo is simply there.
class LinkDoneScreen extends StatefulWidget {
  const LinkDoneScreen({
    super.key,
    this.name,
    required this.detail,
    required this.steps,
    required this.onFollow,
  });

  /// The donor's first name (null for someone without a profile).
  final String? name;

  /// "Votre colis part de Paris le 12 janvier."
  final String detail;
  final List<LinkStep> steps;
  final VoidCallback onFollow;

  @override
  State<LinkDoneScreen> createState() => _LinkDoneScreenState();
}

class _LinkDoneScreenState extends State<LinkDoneScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (LiaMotion.of(context).reduce) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      bottomNavigationBar: LiaBottomBar(
        child: FilledButton(
          onPressed: widget.onFollow,
          child: Text(l.linkFollow),
        ),
      ),
      body: LiaMotif(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            children: [
              Center(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => LiaLogo(
                    width: (width * 0.5).clamp(150, 230).toDouble(),
                    color: c.ok,
                    // cubic-bezier(.2, .8, .2, 1), the brand's curve.
                    progress: const Cubic(0.2, 0.8, 0.2, 1).transform(_c.value),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  l.linkDoneTitle,
                  textAlign: TextAlign.center,
                  style: LiaText.display(size: 34).copyWith(color: c.ok),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                (widget.name ?? '').isEmpty
                    ? l.linkDoneBodyAnon(widget.detail)
                    : l.linkDoneBody(widget.name!, widget.detail),
                textAlign: TextAlign.center,
                style: LiaText.body(size: 16, height: 1.4, color: c.ink),
              ),
              const SizedBox(height: 28),
              for (var i = 0; i < widget.steps.length; i++)
                _StepRow(
                  step: widget.steps[i],
                  last: i == widget.steps.length - 1,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.last});

  final LinkStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: step.done ? c.ok : c.line,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: LiaBrandIcon(
                    LiaBrandIcons.lienFait,
                    size: 18,
                    color: step.done
                        ? (dark ? c.paper : Colors.white)
                        : c.muted,
                  ),
                ),
              ),
              if (!last) Expanded(child: Container(width: 2, color: c.line2)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: LiaText.body(size: 15, weight: 700, color: c.ink),
                  ),
                  if (step.detail != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      step.detail!,
                      style: LiaText.body(size: 13, color: c.muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
