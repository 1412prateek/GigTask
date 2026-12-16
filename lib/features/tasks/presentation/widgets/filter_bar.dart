import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/presentation/providers/task_providers.dart';

/// Two-row filter chip bar for status and priority filtering.
class FilterBar extends ConsumerWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedStatus = ref.watch(statusFilterProvider);
    final selectedPriority = ref.watch(priorityFilterProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: StatusFilter.values.map((status) {
              final selected = selectedStatus == status;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _FilterPill(
                  label: status.label,
                  selected: selected,
                  usePrimaryStyle: true,
                  onTap: () =>
                      ref.read(statusFilterProvider.notifier).setStatus(status),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _FilterPill(
                  label: 'All priorities',
                  selected: selectedPriority == null,
                  usePrimaryStyle: false,
                  onTap: () => ref
                      .read(priorityFilterProvider.notifier)
                      .setPriority(null),
                ),
              ),
              ...TaskPriority.values.reversed.map((priority) {
                final selected = selectedPriority == priority;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterPill(
                    label: priority.label,
                    selected: selected,
                    usePrimaryStyle: false,
                    onTap: () => ref
                        .read(priorityFilterProvider.notifier)
                        .setPriority(priority),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.usePrimaryStyle,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool usePrimaryStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final bgColor = selected
        ? (usePrimaryStyle
              ? colorScheme.primary
              : colorScheme.secondaryContainer)
        : colorScheme.surfaceContainerLowest;
    final fgColor = selected
        ? (usePrimaryStyle
              ? colorScheme.onPrimary
              : colorScheme.onSecondaryContainer)
        : colorScheme.onSurfaceVariant;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: BoxConstraints(minHeight: usePrimaryStyle ? 36 : 32),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: selected
                ? null
                : Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style:
                (usePrimaryStyle
                        ? theme.textTheme.labelMedium
                        : theme.textTheme.labelSmall)
                    ?.copyWith(color: fgColor, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

