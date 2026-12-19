import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';
import 'app_card.dart';

/// A card with a tappable header that expands to reveal [child].
///
/// Uncontrolled by default; pass [expanded] together with
/// [onExpansionChanged] to control it from a parent.
class AppAccordion extends StatefulWidget {
  const AppAccordion({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.leading,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget child;
  final bool? expanded;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<AppAccordion> createState() => _AppAccordionState();
}

class _AppAccordionState extends State<AppAccordion> {
  late bool _expanded = widget.expanded ?? widget.initiallyExpanded;

  bool get _isExpanded => widget.expanded ?? _expanded;

  void _toggle() {
    final next = !_isExpanded;
    if (widget.expanded == null) setState(() => _expanded = next);
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = context.colors;
    final expanded = _isExpanded;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            child: InkWell(
              onTap: _toggle,
              child: Padding(
                padding: EdgeInsets.all(tokens.spaceXl),
                child: Row(
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      SizedBox(width: tokens.spaceLg),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: context.textStyles.titleMedium,
                          ),
                          if (widget.subtitle != null) ...[
                            SizedBox(height: tokens.spaceXxs),
                            Text(
                              widget.subtitle!,
                              style: context.textStyles.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: tokens.spaceLg),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: tokens.animationDuration,
                      child: Icon(
                        Icons.expand_more,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: tokens.animationDuration,
            sizeCurve: Curves.easeInOut,
            crossFadeState: expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spaceXl,
                0,
                tokens.spaceXl,
                tokens.spaceXl,
              ),
              child: SizedBox(width: double.infinity, child: widget.child),
            ),
          ),
        ],
      ),
    );
  }
}

/// Data for a single section inside an [AppAccordionGroup].
@immutable
class AppAccordionItem {
  const AppAccordionItem({
    required this.title,
    required this.child,
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget child;
}

/// A vertical list of accordions. When [allowMultiple] is false, opening one
/// section closes the others.
class AppAccordionGroup extends StatefulWidget {
  const AppAccordionGroup({
    super.key,
    required this.items,
    this.allowMultiple = false,
    this.initiallyExpanded = const {},
    this.spacing,
  });

  final List<AppAccordionItem> items;
  final bool allowMultiple;

  /// Indexes of items expanded on first build.
  final Set<int> initiallyExpanded;

  /// Gap between items. Defaults to [AppTokens.spaceMd].
  final double? spacing;

  @override
  State<AppAccordionGroup> createState() => _AppAccordionGroupState();
}

class _AppAccordionGroupState extends State<AppAccordionGroup> {
  late final Set<int> _expanded = widget.allowMultiple
      ? {...widget.initiallyExpanded}
      : widget.initiallyExpanded.take(1).toSet();

  void _onChanged(int index, bool expanded) {
    setState(() {
      if (!widget.allowMultiple) _expanded.clear();
      if (expanded) {
        _expanded.add(index);
      } else {
        _expanded.remove(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final gap = widget.spacing ?? context.tokens.spaceMd;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.items.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          AppAccordion(
            title: widget.items[i].title,
            subtitle: widget.items[i].subtitle,
            leading: widget.items[i].leading,
            expanded: _expanded.contains(i),
            onExpansionChanged: (value) => _onChanged(i, value),
            child: widget.items[i].child,
          ),
        ],
      ],
    );
  }
}
