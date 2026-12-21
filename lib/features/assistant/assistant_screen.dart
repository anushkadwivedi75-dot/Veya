import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../data/providers/veya_providers.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _sending = false;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    _inputCtrl.clear();
    setState(() => _sending = true);
    await ref.read(assistantChatProvider.notifier).sendMessage(trimmed);
    if (!mounted) return;
    setState(() => _sending = false);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(assistantChatProvider);
    final lang = ref.watch(languageProvider);
    final service = ref.watch(assistantServiceProvider);
    final ui = service.uiStrings(lang);
    final localizedSuggestions = service.suggestedQuestions(lang);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.learnAccent(isDark);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            FeatureIconBadge(
              icon: Icons.auto_awesome_outlined,
              backgroundColor: AppColors.softSage(context),
              iconColor: accent,
              size: 32,
              radius: 10,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                ui.title,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: ui.languageTooltip,
            onSelected: (c) => ref.read(languageProvider.notifier).setLanguage(c),
            itemBuilder: (context) => AppStrings.supportedLanguages
                .map((l) => PopupMenuItem(value: l.code, child: Text(l.nativeName)))
                .toList(),
            icon: const Icon(Icons.translate_rounded),
          ),
          IconButton(
            tooltip: ui.clearTooltip,
            onPressed: () => ref.read(assistantChatProvider.notifier).clear(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ResponsiveContainer(
                maxWidth: 700,
                padding: EdgeInsets.zero,
                child: ListView(
                  controller: _scrollCtrl,
                  padding: EdgeInsets.fromLTRB(
                    Responsive.horizontalPadding(context),
                    10,
                    Responsive.horizontalPadding(context),
                    16,
                  ),
                  children: [
                    SoftInfoBanner(
                      icon: Icons.school_outlined,
                      text: ui.bannerText,
                    ),
                    const SizedBox(height: 16),
                    ...messages.map((msg) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: msg.isUser
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Container(
                              constraints: const BoxConstraints(maxWidth: 520),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: msg.isUser
                                    ? (isDark
                                        ? AppColors.darkPrimary
                                        : AppColors.secondary)
                                    : AppColors.cardSurface(context),
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(18),
                                  topRight: const Radius.circular(18),
                                  bottomLeft: Radius.circular(msg.isUser ? 18 : 4),
                                  bottomRight: Radius.circular(msg.isUser ? 4 : 18),
                                ),
                                border: msg.isUser
                                    ? null
                                    : Border.all(
                                        color: AppColors.borderColor(context),
                                      ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    msg.text,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: msg.isUser
                                              ? (isDark
                                                  ? AppColors.darkBackground
                                                  : Colors.white)
                                              : AppColors.textMain(context),
                                          height: 1.5,
                                        ),
                                  ),
                                  if (msg.disclaimer != null) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      msg.disclaimer!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            fontSize: 10.5,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (msg.followUpSuggestions.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: msg.followUpSuggestions
                                    .map(
                                      (s) => ActionChip(
                                        label: Text(
                                          s,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        onPressed: () => _send(s),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                    if (_sending)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 140,
                          child: LoadingSkeleton(height: 36, radius: 14),
                        ),
                      ),
                    const SizedBox(height: 10),
                    if (messages.length <= 2) ...[
                      Text(
                        ui.suggestedHeader,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: localizedSuggestions
                            .map(
                              (q) => ActionChip(
                                label: Text(q),
                                onPressed: () => _send(q),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Input bar
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardSurface(context),
                border: Border(
                  top: BorderSide(color: AppColors.borderColor(context)),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                14,
                10,
                14,
                MediaQuery.paddingOf(context).bottom + 10,
              ),
              child: ResponsiveContainer(
                maxWidth: 700,
                padding: EdgeInsets.zero,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _send,
                        decoration: InputDecoration(
                          hintText: ui.inputHint,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _sending ? null : () => _send(_inputCtrl.text),
                      style: IconButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(46, 46),
                      ),
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
