// ─────────────────────────────────────────────────────────────
// widgets/search/search_history_dropdown.dart
// Dropdown des recherches récentes
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/map_providers.dart';
import '../../utils/campus_theme.dart';

class SearchHistoryDropdown extends ConsumerWidget {
  const SearchHistoryDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(searchProvider).history;
    final notifier = ref.read(searchProvider.notifier);

    if (history.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // En-tête
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
          child: Row(children: [
            const Icon(Icons.history_rounded, size: 16, color: AppColors.textMuted),
            const SizedBox(width: 8),
            const Text('Recherches récentes',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const Spacer(),
            GestureDetector(
              onTap: notifier.clearHistory,
              child: const Text('Tout effacer',
                style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        const Divider(height: 1, color: AppColors.surfaceBorder),

        // Entrées
        ...history.map((term) => InkWell(
          onTap: () => notifier.applyHistory(term),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Container(
                width: 34, height: 34,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.history_rounded, size: 16, color: AppColors.textMuted),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(term,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ))),
              GestureDetector(
                onTap: () => notifier.removeHistory(term),
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.close_rounded, size: 15, color: AppColors.textMuted),
                ),
              ),
            ]),
          ),
        )),
        const SizedBox(height: 6),
      ]),
    );
  }
}
