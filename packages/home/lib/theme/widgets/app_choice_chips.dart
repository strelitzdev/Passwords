import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

/// A wrapping group of single-select choice chips.
///
/// Tapping the selected chip deselects it and reports `null`.
class AppChoiceChips<T> extends StatelessWidget {
  const AppChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelected,
    this.labelBuilder,
  });

  final List<T> values;
  final T? selected;
  final ValueChanged<T?> onSelected;

  /// Defaults to `value.toString()`.
  final String Function(T value)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    final gap = context.tokens.spaceSm;

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(labelBuilder?.call(value) ?? value.toString()),
            selected: selected == value,
            onSelected: (isSelected) => onSelected(isSelected ? value : null),
          ),
      ],
    );
  }
}
