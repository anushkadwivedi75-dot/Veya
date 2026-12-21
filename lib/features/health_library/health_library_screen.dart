import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../core/widgets/veya_illustrations.dart';
import '../../data/models/health_records.dart';
import '../../data/repositories/demo_data.dart';

class HealthLibraryScreen extends StatefulWidget {
  const HealthLibraryScreen({super.key});

  @override
  State<HealthLibraryScreen> createState() => _HealthLibraryScreenState();
}

class _HealthLibraryScreenState extends State<HealthLibraryScreen> {
  String _selectedCategory = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.learnAccent(isDark);

    final filtered = DemoData.articles.where((a) {
      final matchesCat =
          _selectedCategory == 'All' || a.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchesQ = q.isEmpty ||
          a.title.toLowerCase().contains(q) ||
          a.summary.toLowerCase().contains(q) ||
          a.category.toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.of(context, 'healthLibrary')),
        actions: [
          IconButton(
            tooltip: AppStrings.of(context, 'veyaAssist'),
            onPressed: () => context.push('/assistant'),
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          padding: EdgeInsets.fromLTRB(
            Responsive.horizontalPadding(context),
            6,
            Responsive.horizontalPadding(context),
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Veya Assist callout
              VeyaCard(
                onTap: () => context.push('/assistant'),
                color: AppColors.softSage(context),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    FeatureIconBadge(
                      icon: Icons.chat_bubble_outline_rounded,
                      backgroundColor: AppColors.cardSurface(context),
                      iconColor: accent,
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.of(context, 'askVeyaAssist'),
                              style: Theme.of(context).textTheme.titleSmall),
                          Text(
                            AppStrings.of(context, 'askVeyaAssistSub'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: AppStrings.of(context, 'searchLibraryHint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: DemoData.articleCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final cat = DemoData.articleCategories[idx];
                    return ChoiceChip(
                      label: Text(
                        AppStrings.articleCategory(cat, VeyaLangScope.of(context)),
                      ),
                      selected: _selectedCategory == cat,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.menu_book_outlined,
                        title: 'No articles matched',
                        subtitle: 'Try another search term or select "All".',
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) =>
                            _ArticleCard(article: filtered[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});
  final EducationalArticle article;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.learnAccent(isDark);

    return VeyaCard(
      onTap: () => context.push('/article/${article.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: VeyaPillTag(
                  label: AppStrings.articleCategory(
                    article.category,
                    VeyaLangScope.of(context),
                  ),
                  backgroundColor: AppColors.softSage(context),
                  color: accent,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${article.readTimeMinutes} ${AppStrings.of(context, 'minRead')}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(article.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            article.summary,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                AppStrings.of(context, 'sampleEditorialNote'),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_rounded, size: 17, color: accent),
            ],
          ),
        ],
      ),
    );
  }
}

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({super.key, required this.articleId});
  final String articleId;

  @override
  Widget build(BuildContext context) {
    final article = DemoData.articles.firstWhere(
      (a) => a.id == articleId,
      orElse: () => DemoData.articles.first,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.learnAccent(isDark);

    final variant = switch (article.category) {
      'PCOS' => ArtworkVariant.pcos,
      'Perimenopause' => ArtworkVariant.perimenopause,
      'Diagnostic Tests' => ArtworkVariant.tests,
      'Understanding Medical Reports' => ArtworkVariant.reports,
      _ => ArtworkVariant.hormones,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.articleCategory(article.category, VeyaLangScope.of(context)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 700,
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context),
              8,
              Responsive.horizontalPadding(context),
              36,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    color: AppColors.softSage(context),
                    border: Border.all(color: AppColors.borderColor(context)),
                  ),
                  child: HormoneMoleculeArtwork(height: 150, variant: variant),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    VeyaPillTag(
                      label: '${article.readTimeMinutes} ${AppStrings.of(context, 'minRead')}',
                      backgroundColor: AppColors.softSage(context),
                      color: accent,
                    ),
                    const SizedBox(width: 8),
                    DemoDataBadge(
                      label: AppStrings.of(context, 'sampleEditorial'),
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  article.title,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  article.summary,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textMuted(context),
                      ),
                ),
                const SizedBox(height: 22),
                ...article.sections.map(
                  (sec) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sec.heading,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sec.body,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  AppStrings.of(context, 'sourceReviewNote'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                ...article.references.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• $r',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => context.push('/assistant'),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(AppStrings.of(context, 'askFollowUp')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
