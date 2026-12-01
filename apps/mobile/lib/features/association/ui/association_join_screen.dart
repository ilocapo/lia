import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import '../data/join_request_repository.dart';

/// A contact request with five fields; the team calls back within 7 days.
/// No document at this stage.
class AssociationJoinScreen extends ConsumerStatefulWidget {
  const AssociationJoinScreen({super.key});

  @override
  ConsumerState<AssociationJoinScreen> createState() =>
      _AssociationJoinScreenState();
}

class _AssociationJoinScreenState extends ConsumerState<AssociationJoinScreen> {
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _lead = TextEditingController();
  final _phone = TextEditingController();
  final _message = TextEditingController();
  OrgKind _kind = OrgKind.orphanage;
  final Map<String, String> _errors = {};
  String? _sendError;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _city, _lead, _phone, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final phone = normalizeBeninPhone(_phone.text);
    setState(() {
      _errors
        ..clear()
        ..addAll({
          if (_name.text.trim().length < 2) 'name': l.assoFieldMissing,
          if (_city.text.trim().length < 2) 'city': l.assoFieldMissing,
          if (_lead.text.trim().length < 2) 'lead': l.assoFieldMissing,
          if (_phone.text.trim().isEmpty)
            'phone': l.assoFieldMissing
          else if (phone == null)
            'phone': l.assoPhoneInvalid,
        });
      _sendError = null;
    });
    if (_errors.isNotEmpty) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(joinRequestRepositoryProvider)
          .send(
            orgName: _name.text.trim(),
            kind: _kind,
            city: _city.text.trim(),
            managerName: _lead.text.trim(),
            whatsappPhone: phone!,
            message: _message.text.trim().isEmpty ? null : _message.text.trim(),
          );
      if (mounted) context.go(Routes.associationJoinSent);
    } catch (_) {
      if (mounted) setState(() => _sendError = l.offlineMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final kinds = {
      OrgKind.orphanage: l.assoKindOrphanage,
      OrgKind.dayCentre: l.assoKindDayCentre,
      OrgKind.association: l.assoKindAssociation,
      OrgKind.other: l.assoKindNgo,
    };
    return LiaPage(
      contextLabel: l.assoContactContext,
      title: l.assoContactTitle,
      subtitle: l.assoContactSubtitle,
      body: [
        _field(l.assoNameLabel, _name, l.assoNamePlaceholder, 'name'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.assoKindLabel,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in kinds.entries)
                  LiaChip(
                    label: e.value,
                    selected: _kind == e.key,
                    onTap: () => setState(() => _kind = e.key),
                  ),
              ],
            ),
          ],
        ),
        _field(l.assoCityLabel, _city, l.assoCityPlaceholder, 'city'),
        _field(l.assoLeadLabel, _lead, l.assoLeadPlaceholder, 'lead'),
        _field(
          l.assoPhoneLabel,
          _phone,
          '01 97 12 34 56',
          'phone',
          help: l.assoPhoneHelp,
          keyboard: TextInputType.phone,
          prefix: '+229 ',
        ),
        _field(
          '${l.assoMessageLabel} (${l.optional})',
          _message,
          l.assoMessagePlaceholder,
          'message',
          lines: 4,
        ),
        if (_sendError != null)
          Semantics(
            liveRegion: true,
            child: Text(
              _sendError!,
              style: LiaText.body(size: 13, color: c.err),
            ),
          ),
      ],
      bottomBar: LiaBottomBar(
        child: LiaButton(label: l.assoSend, busy: _busy, onPressed: _send),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String hint,
    String key, {
    String? help,
    TextInputType? keyboard,
    String? prefix,
    int lines = 1,
  }) {
    final c = context.colors;
    final error = _errors[key];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          minLines: lines,
          maxLines: lines,
          textCapitalization: lines > 1
              ? TextCapitalization.sentences
              : TextCapitalization.words,
          style: LiaText.body(size: 17, color: c.ink),
          onChanged: (_) {
            if (_errors.containsKey(key)) setState(() => _errors.remove(key));
          },
          decoration: InputDecoration(
            hintText: hint,
            prefixText: prefix,
            prefixStyle: LiaText.body(size: 17, weight: 600, color: c.muted),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(error, style: LiaText.body(size: 13, color: c.err)),
          ),
        ] else if (help != null) ...[
          const SizedBox(height: 6),
          Text(help, style: Theme.of(context).textTheme.labelSmall),
        ],
      ],
    );
  }
}

/// "Merci, nous vous rappelons." with the next steps and their delays.
class AssociationJoinSentScreen extends StatelessWidget {
  const AssociationJoinSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final ink = c.onSun;
    final width = MediaQuery.sizeOf(context).width;
    final steps = [l.assoSentStep1, l.assoSentStep2, l.assoSentStep3];
    return Scaffold(
      backgroundColor: c.sun,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
          children: [
            Center(
              child: ExcludeSemantics(
                child: Image.asset(
                  LiaIllustration.lienColis.asset,
                  package: 'lia_core',
                  width: 240,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(
                l.assoSentTitle,
                style: LiaText.display(
                  size: (width * 0.1).clamp(32, 42),
                  letterSpacing: -1.6,
                  height: 1,
                ).copyWith(color: ink),
              ),
            ),
            const SizedBox(height: 20),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: ink, width: 1.5)),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < steps.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        border: i < steps.length - 1
                            ? Border(
                                bottom: BorderSide(
                                  color: ink.withValues(alpha: 0.22),
                                ),
                              )
                            : null,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text(
                              '${i + 1}',
                              style: LiaText.body(
                                size: 15,
                                weight: 700,
                                color: ink,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              steps[i],
                              style: LiaText.body(
                                size: 15,
                                height: 21 / 15,
                                color: ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ink,
                foregroundColor: LiaColors.light.paper,
              ),
              onPressed: () => context.go(Routes.welcome),
              child: Text(l.assoSentBack),
            ),
          ],
        ),
      ),
    );
  }
}
