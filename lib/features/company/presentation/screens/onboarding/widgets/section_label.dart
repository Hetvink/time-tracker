import 'package:flutter/material.dart';

import '../../../../../../core/widgets/ui_kit.dart';

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        text,
        style: context.text.labelLarge?.copyWith(
          color: context.colors.textMuted,
        ),
      ),
    );
  }
}
