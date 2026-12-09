import 'package:flutter/material.dart';

import '../../data/models/application_stage.dart';

/// Горизонтальний ряд фільтрів за етапом заявки.
class StageFilterBar extends StatelessWidget {
  const StageFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ApplicationStage? selected;
  final ValueChanged<ApplicationStage?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Усі'),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final stage in ApplicationStage.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(stage.label),
                selected: selected == stage,
                onSelected: (_) => onSelected(stage),
              ),
            ),
        ],
      ),
    );
  }
}
