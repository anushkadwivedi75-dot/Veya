import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../data/models/test_models.dart';
import '../../data/providers/veya_providers.dart';

class TestHistoryScreen extends ConsumerStatefulWidget {
  const TestHistoryScreen({super.key});

  @override
  ConsumerState<TestHistoryScreen> createState() => _TestHistoryScreenState();
}

class _TestHistoryScreenState extends ConsumerState<TestHistoryScreen> {
  String _query = '';
  String _markerFilter = 'All';
  bool _newestFirst = true;

  static const _filters = ['All', 'LH', 'PdG', 'FSH', 'E3G'];

  @override
  Widget build(BuildContext context) {
    final allTests = ref.watch(testRecordsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filtered = allTests.where((t) {
      final matchesMarker =
          _markerFilter == 'All' || t.biomarkerCode == _markerFilter;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          t.testName.toLowerCase().contains(q) ||
          t.biomarkerCode.toLowerCase().contains(q) ||
          t.biomarkerName.toLowerCase().contains(q);
      return matchesMarker && matchesQuery;
    }).toList()
      ..sort((a, b) => _newestFirst
          ? b.timestamp.compareTo(a.timestamp)
          : a.timestamp.compareTo(b.timestamp));

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.of(context, 'testHistory')),
        actions: [
          IconButton(
            tooltip: _newestFirst ? 'Sort oldest first' : 'Sort newest first',
            onPressed: () => setState(() => _newestFirst = !_newestFirst),
            icon: Icon(
              _newestFirst ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          padding: EdgeInsets.fromLTRB(
            Responsive.horizontalPadding(context),
            8,
            Responsive.horizontalPadding(context),
            24,
          ),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: AppStrings.of(context, 'searchMarkerHint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final f = _filters[idx];
                    return ChoiceChip(
                      label: Text(f),
                      selected: _markerFilter == f,
                      onSelected: (_) => setState(() => _markerFilter = f),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: AppStrings.of(context, 'noMatchingTests'),
                        subtitle: AppStrings.of(context, 'testingHeroSub'),
                        actionLabel: AppStrings.of(context, 'scanStrip'),
                        onAction: () => context.go('/test'),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final record = filtered[i];
                          final isPcos = record.category == TestCategory.pcos;
                          return VeyaCard(
                            onTap: () =>
                                context.push('/test-result', extra: record),
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                FeatureIconBadge(
                                  icon: Icons.biotech_outlined,
                                  backgroundColor: isPcos
                                      ? AppColors.softLavender(context)
                                      : AppColors.softRose(context),
                                  iconColor: isPcos
                                      ? AppColors.testingAccent(isDark)
                                      : AppColors.reportsAccent(isDark),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              '${record.biomarkerCode} · ${record.formattedResult}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall,
                                            ),
                                          ),
                                          if (record.isDemoData) ...[
                                            const SizedBox(width: 6),
                                            const DemoDataBadge(compact: true),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        record.testName,
                                        style: Theme.of(context).textTheme.bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        DateFormat('d MMM yyyy · h:mm a')
                                            .format(record.timestamp),
                                        style: Theme.of(context).textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete record',
                                  onPressed: () =>
                                      _confirmDelete(context, ref, record),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.textMuted(context),
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, TestRecord record) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete test record?'),
        content: Text(
          'Remove the ${record.biomarkerCode} reading from ${DateFormat('d MMM yyyy').format(record.timestamp)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.of(ctx, 'cancel')),
          ),
          TextButton(
            onPressed: () async {
              await ref
                  .read(testRecordsProvider.notifier)
                  .deleteRecord(record.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(AppStrings.of(ctx, 'delete')),
          ),
        ],
      ),
    );
  }
}
