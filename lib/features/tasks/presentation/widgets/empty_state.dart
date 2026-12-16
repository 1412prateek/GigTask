import 'package:flutter/material.dart';

/// Empty state displayed when there are no tasks or no filter matches.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.isFiltered,
    this.onClearFilters,
    this.onCreateTask,
  });

  final bool isFiltered;
  final VoidCallback? onClearFilters;
  final VoidCallback? onCreateTask;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFiltered
                  ? Icons.filter_list_off_rounded
                  : Icons.task_alt_rounded,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              isFiltered ? 'No matching tasks' : 'No tasks yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isFiltered
                  ? 'Try clearing your priority, status, or search filter.'
                  : 'Tap + to add your first delivery, shift, or client task.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (isFiltered && onClearFilters != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onClearFilters,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Clear filters'),
              ),
            ] else if (!isFiltered && onCreateTask != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onCreateTask,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Add a task'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

