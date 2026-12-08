import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_spacing.dart';

/// Responsive multi-column editorial grid that sizes rows naturally to card
/// content, preventing fixed-extent overflow across viewports and text scales.
class EditorialCardGrid extends StatelessWidget {
  const EditorialCardGrid({
    super.key,
    required this.columns,
    required this.children,
    this.horizontalSpacing = AppSpacing.md,
    this.verticalSpacing = AppSpacing.md,
  });

  final int columns;
  final List<Widget> children;
  final double horizontalSpacing;
  final double verticalSpacing;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    if (columns <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            children[i],
            if (i < children.length - 1) SizedBox(height: verticalSpacing),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      final rowItems = <Widget>[];
      for (var col = 0; col < columns; col++) {
        final index = start + col;
        if (col > 0) {
          rowItems.add(SizedBox(width: horizontalSpacing));
        }
        if (index < children.length) {
          rowItems.add(Expanded(child: children[index]));
        } else {
          rowItems.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rowItems,
          ),
        ),
      );
      if (start + columns < children.length) {
        rows.add(SizedBox(height: verticalSpacing));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
