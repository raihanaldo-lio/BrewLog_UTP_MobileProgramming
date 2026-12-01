import 'package:flutter/material.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/theme/input_styles.dart';

class BrewSearchField extends StatelessWidget {
  const BrewSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onSubmitted,
    this.hint = 'Search coffee by name',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: TextInputAction.search,
          style: context.tt.bodyLarge,
          decoration: brewInput(
            context,
            hint: hint,
            prefixIcon: Icon(Icons.search, color: c.textMuted),
            suffixIcon: value.text.isEmpty
                ? (onSubmitted == null
                      ? null
                      : IconButton(
                          tooltip: 'Search',
                          icon: const Icon(Icons.arrow_forward),
                          onPressed: () => onSubmitted!(controller.text),
                        ))
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
        );
      },
    );
  }
}
