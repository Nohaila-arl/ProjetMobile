// ─────────────────────────────────────────────────────────────
// widgets/map/filter_bar.dart
// Barre de chips de filtrage par catégorie
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/locations_data.dart';
import '../../models/campus_models.dart';
import '../../providers/map_providers.dart';
import '../../utils/campus_theme.dart';

class FilterBar extends ConsumerWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(filterProvider);

    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: kFilterCategories.map((cat) {
            final active = current == cat;
            final color  = categoryColor(cat);

            return GestureDetector(
              onTap: () => ref.read(filterProvider.notifier).state =
                  active ? MarkerCategory.tous : cat,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color:  active ? color : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: active ? color : AppColors.surfaceBorder),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(categoryIcon(cat), size: 13,
                    color: active ? Colors.white : color),
                  const SizedBox(width: 5),
                  Text(categoryLabel(cat),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? Colors.white : AppColors.textSecondary,
                    )),
                ]),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
