import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../models/city.dart';

/// Horizontal chips: "All" plus one per city. [selected] == null means All.
class CityFilterBar extends StatelessWidget {
  const CityFilterBar({
    super.key,
    required this.cities,
    required this.selected,
    required this.onSelected,
  });

  final List<City> cities;
  final City? selected;
  final ValueChanged<City?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (cities.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: selected == null,
              selectedColor: AppColors.lavender,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final c in cities)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(c.name),
                selected: selected != null && selected!.id == c.id,
                selectedColor: AppColors.lavender,
                onSelected: (_) => onSelected(c),
              ),
            ),
        ],
      ),
    );
  }
}