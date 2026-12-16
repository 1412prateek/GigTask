import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gigtask/core/errors/failures.dart';
import 'package:gigtask/core/utils/date_utils.dart';
import 'package:gigtask/features/auth/presentation/providers/auth_providers.dart';
import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/presentation/pages/task_form_page.dart';
import 'package:gigtask/features/tasks/presentation/providers/task_providers.dart';
import 'package:gigtask/features/tasks/presentation/widgets/empty_state.dart';
import 'package:gigtask/features/tasks/presentation/widgets/error_state.dart';
import 'package:gigtask/features/tasks/presentation/widgets/filter_bar.dart';
import 'package:gigtask/features/tasks/presentation/widgets/task_tile.dart';

/// Primary task dashboard displaying header, summary, filters, and task list.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).setQuery('');
    ref.read(priorityFilterProvider.notifier).setPriority(null);
    ref.read(statusFilterProvider.notifier).setStatus(StatusFilter.all);
  }

  Future<void> _openTaskForm([Task? task]) async {
    final result = await Navigator.of(context).push<Task?>(
      MaterialPageRoute<Task?>(builder: (_) => TaskFormPage(task: task)),
    );
    if (!mounted) return;
    if (result != null) {
      _showUndoSnackBar(result);
    }
  }

  Future<void> _confirmDelete(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('Remove "${task.title}" from your task list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final deleted = await ref
        .read(taskControllerProvider.notifier)
        .deleteTask(task.id);
    if (!mounted) return;
    if (deleted) {
      _showUndoSnackBar(task);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete task. Try again.')),
      );
    }
  }

  void _showUndoSnackBar(Task deletedTask) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${deletedTask.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            ref.read(taskControllerProvider.notifier).restoreTask(deletedTask);
          },
        ),
      ),
    );
  }

  Future<void> _confirmLogout(String email) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out'),
        content: Text('Signed in as $email.\nDo you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final user = ref.watch(authStateProvider).value;
    final filteredTasksAsync = ref.watch(filteredTasksProvider);
    final summary = ref.watch(taskSummaryProvider);
    final priorityFilter = ref.watch(priorityFilterProvider);
    final statusFilter = ref.watch(statusFilterProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    final hasActiveFilters =
        priorityFilter != null ||
        statusFilter != StatusFilter.all ||
        searchQuery.trim().isNotEmpty;

    final initials = _userInitials(user?.email ?? '');

    return Scaffold(
      body: Column(
        children: [
          _HeaderBanner(
            initials: initials,
            remainingCount: summary.remaining,
            searchController: _searchController,
            onSearchChanged: (value) {
              ref.read(searchQueryProvider.notifier).setQuery(value);
            },
            onAccountTap: () => _confirmLogout(user?.email ?? ''),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(tasksStreamProvider);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                children: [
                  _SummaryStrip(summary: summary),
                  const SizedBox(height: 16),
                  const FilterBar(),
                  const SizedBox(height: 18),
                  filteredTasksAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, _) => ErrorState(
                      message: error is Failure
                          ? error.message
                          : 'Something went wrong while loading your tasks.',
                      onRetry: () => ref.invalidate(tasksStreamProvider),
                    ),
                    data: (tasks) {
                      if (tasks.isEmpty) {
                        return EmptyState(
                          isFiltered: hasActiveFilters,
                          onClearFilters: _clearFilters,
                          onCreateTask: () => _openTaskForm(),
                        );
                      }
                      return _GroupedTaskList(
                        tasks: tasks,
                        onToggle: (task) => ref
                            .read(taskControllerProvider.notifier)
                            .toggleCompletion(task),
                        onTap: _openTaskForm,
                        onDelete: _confirmDelete,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskForm(),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New task'),
      ),
    );
  }

  String _userInitials(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return 'GT';
    final namePart = trimmed.split('@').first;
    final segments = namePart
        .split(RegExp(r'[._\-]'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (segments.length >= 2) {
      return '${segments[0][0]}${segments[1][0]}'.toUpperCase();
    }
    return namePart.length >= 2
        ? namePart.substring(0, 2).toUpperCase()
        : namePart[0].toUpperCase();
  }
}

class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner({
    required this.initials,
    required this.remainingCount,
    required this.searchController,
    required this.onSearchChanged,
    required this.onAccountTap,
  });

  final String initials;
  final int remainingCount;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onAccountTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.grid_view_rounded,
                      size: 20,
                      color: colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppDateUtils.formatHeaderDate(DateTime.now()),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.9,
                        ),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: onAccountTap,
                  customBorder: const CircleBorder(),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    child: Text(
                      initials,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My tasks',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$remainingCount remaining',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer.withValues(
                      alpha: 0.9,
                    ),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search tasks or routes...',
                fillColor: colorScheme.surfaceContainerLowest,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.summary});

  final TaskSummary summary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Total',
            count: summary.total,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            label: 'Completed',
            count: summary.completed,
            color: colorScheme.secondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            label: 'Overdue',
            count: summary.overdue,
            color: summary.overdue > 0
                ? colorScheme.error
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupedTaskList extends StatelessWidget {
  const _GroupedTaskList({
    required this.tasks,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  final List<Task> tasks;
  final ValueChanged<Task> onToggle;
  final ValueChanged<Task> onTap;
  final ValueChanged<Task> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final now = DateTime.now();

    final grouped = <String, List<Task>>{};
    for (final task in tasks) {
      final label = AppDateUtils.groupLabel(task.dueDate, now: now);
      grouped.putIfAbsent(label, () => []).add(task);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  entry.key,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: entry.key == 'Overdue'
                        ? colorScheme.error
                        : colorScheme.onSurface,
                  ),
                ),
              ),
              ...entry.value.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TaskTile(
                    task: task,
                    onToggleComplete: () => onToggle(task),
                    onTap: () => onTap(task),
                    onDelete: () => onDelete(task),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

