import 'package:flutter/material.dart';
import 'package:lia_core/lia_core.dart';

/// Placeholder for screens not built yet (see docs/ECRANS.md).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(path, style: LiaText.mono(size: 13))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Knot(width: 48, color: c.ink),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context).comingSoon,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
