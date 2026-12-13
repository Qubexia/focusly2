import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../coins/presentation/cubit/coins_cubit.dart';
import '../../../coins/presentation/widgets/coin_widgets.dart';
import '../../data/models/ai_models.dart';
import '../cubit/ai_notes_cubit.dart';
import '../widgets/ai_job_groups.dart';
import '../widgets/ai_type_style.dart';
import 'ai_create_page.dart';
import 'ai_result_navigation.dart';

class AiNotesHubPage extends StatelessWidget {
  const AiNotesHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AiNotesCubit()..loadHub(),
      child: const _AiNotesHubView(),
    );
  }
}

class _AiNotesHubView extends StatelessWidget {
  const _AiNotesHubView();

  Future<void> _confirmDeletePack(
    BuildContext context,
    AiJobGroup group,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiDeletePackTitle),
        content: Text(l10n.aiDeletePackMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AiNotesCubit>().deleteJobPack(group.jobId);
    }
  }

  Future<void> _openCreate(
    BuildContext context,
    AiJobType type,
    String? subjectId,
  ) async {
    final cubit = context.read<AiNotesCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AiCreatePage(type: type, subjectId: subjectId),
      ),
    );
    if (subjectId != null) await cubit.loadArtifacts(subjectId);
  }

  List<String> _pillsFor(AppLocalizations l10n, AiJobGroup group) {
    switch (group.type) {
      case AiJobType.studyPack:
        final cards = group.artifacts
            .where((a) => a.kind == 'flashcards')
            .fold<int>(0, (n, a) => n + a.flashcards.length);
        final questions = group.artifacts
            .where((a) => a.kind == 'questions')
            .fold<int>(0, (n, a) => n + a.questions.length);
        return [l10n.aiCardsCount(cards), l10n.aiQuestionsCount(questions)];
      case AiJobType.quiz:
        return [
          l10n.aiQuestionsCount(group.artifacts.first.quizQuestions.length),
        ];
      case AiJobType.examQuestions:
        return [
          l10n.aiQuestionsCount(group.artifacts.first.examQuestions.length),
        ];
      case AiJobType.explain:
      case AiJobType.solve:
        return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AiNotesCubit, AiNotesState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.feedbackMessage!)));
          context.read<AiNotesCubit>().clearFeedback();
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        final jobGroups = groupArtifactsByJob(state.artifacts);
        final dateFormat = DateFormat.MMMd(l10n.localeName).add_jm();
        final selectedSubject = state.subjects
            .where((subject) => subject.id == state.selectedSubjectId)
            .cast<dynamic>()
            .firstOrNull;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.aiNotesTitle),
            actions: const [
              Padding(
                padding: EdgeInsetsDirectional.only(end: 12),
                child: Center(child: CoinBalanceChip()),
              ),
            ],
          ),
          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.subjects.isEmpty
              ? _EmptySubjects(onAddSubject: () => context.push('/subjects'))
              : DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: Theme.of(context).brightness == Brightness.dark
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF08111E),
                              AppColors.backgroundDark,
                              Color(0xFF10213A),
                            ],
                          )
                        : const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFF7FAFF),
                              Color(0xFFEAF3FF),
                              Colors.white,
                            ],
                          ),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                    children: [
                      _HubHeroCard(
                        subjectName:
                            selectedSubject?.name ?? l10n.aiYourSubject,
                        packsCount: jobGroups.length,
                      ),
                      const SizedBox(height: 22),
                      Text(
                        l10n.aiHubActionsTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ActionsGrid(
                        onTap: (type) =>
                            _openCreate(context, type, state.selectedSubjectId),
                      ),
                      const SizedBox(height: 24),
                      _GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.aiBrowsePacksTitle,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 12),
                            AppSelectField<String>(
                              value: state.selectedSubjectId,
                              hint: l10n.aiSubjectLabel,
                              sheetTitle: l10n.aiSubjectLabel,
                              emptyTitle: l10n.subjectsEmptyTitle,
                              emptyActionLabel: l10n.subjectsCreateSubject,
                              onEmptyAction: () => context.push('/subjects'),
                              options: state.subjects
                                  .map(
                                    (s) => AppSelectOption<String>(
                                      value: s.id,
                                      label: s.name,
                                      color:
                                          parseHexColor(s.color) ??
                                          AppColors.primary,
                                    ),
                                  )
                                  .toList(),
                              onChanged: (id) {
                                if (id != null) {
                                  context.read<AiNotesCubit>().selectSubject(
                                    id,
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.aiRecentResultsTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.aiRecentResultsSubtitle,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(height: 1.6),
                      ),
                      const SizedBox(height: 16),
                      if (state.isLoadingArtifacts)
                        const Center(child: CircularProgressIndicator())
                      else if (jobGroups.isEmpty)
                        const _HubEmptyPacks()
                      else
                        ...jobGroups.map(
                          (group) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Dismissible(
                              key: ValueKey(group.jobId),
                              direction: DismissDirection.endToStart,
                              confirmDismiss: (_) async {
                                await _confirmDeletePack(context, group);
                                return false;
                              },
                              background: Container(
                                alignment: AlignmentDirectional.centerEnd,
                                padding: const EdgeInsetsDirectional.only(
                                  end: 24,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(26),
                                ),
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.error,
                                ),
                              ),
                              child: _PackListCard(
                                type: group.type,
                                // Study packs carry no title of their own;
                                // the type name already shows as the label.
                                title: group.title.isNotEmpty
                                    ? group.title
                                    : group.type == AiJobType.studyPack
                                        ? l10n.aiStudyPack
                                        : group.type.title(l10n),
                                date: group.createdAt != null
                                    ? dateFormat.format(group.createdAt!)
                                    : '',
                                preview: group.preview,
                                pills: _pillsFor(l10n, group),
                                isRtl: _looksArabic(
                                  '${group.title} ${group.preview}',
                                ),
                                isDeleting: state.deletingJobId == group.jobId,
                                onTap: () async {
                                  await openAiResult(
                                    context,
                                    group.artifacts,
                                    subjectName:
                                        selectedSubject?.name as String?,
                                  );
                                  if (context.mounted &&
                                      state.selectedSubjectId != null) {
                                    await context
                                        .read<AiNotesCubit>()
                                        .loadArtifacts(
                                          state.selectedSubjectId!,
                                        );
                                  }
                                },
                                onDelete: () =>
                                    _confirmDeletePack(context, group),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _EmptySubjects extends StatelessWidget {
  const _EmptySubjects({required this.onAddSubject});

  final VoidCallback onAddSubject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_outlined, size: 56),
            const SizedBox(height: 16),
            Text(l10n.aiNoSubjectsMessage, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onAddSubject,
              child: Text(l10n.aiGoToSubjects),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubHeroCard extends StatelessWidget {
  const _HubHeroCard({required this.subjectName, required this.packsCount});

  final String subjectName;
  final int packsCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aiNotesStudio,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.aiNotesStudioSubtitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.aiSubjectName(subjectName),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HeroBadge(
                icon: Icons.auto_stories_rounded,
                label: l10n.aiPacksCount(packsCount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _PackListCard extends StatelessWidget {
  const _PackListCard({
    required this.type,
    required this.title,
    required this.date,
    required this.preview,
    required this.pills,
    required this.isRtl,
    required this.isDeleting,
    required this.onTap,
    required this.onDelete,
  });

  final AiJobType type;
  final String title;
  final String date;
  final String preview;
  final List<String> pills;
  final bool isRtl;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = AiTypeStyle.of(type);
    final theme = Theme.of(context);
    return InkWell(
      onTap: isDeleting ? null : onTap,
      borderRadius: BorderRadius.circular(26),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: style.gradient),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(style.icon, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type.title(l10n),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: style.color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDeleting)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    tooltip: l10n.aiDeletePackTooltip,
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                    ),
                  ),
              ],
            ),
            if (preview.isNotEmpty) ...[
              const SizedBox(height: 12),
              Directionality(
                textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                child: Text(
                  preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final pill in pills) _InfoPill(label: pill),
                if (date.isNotEmpty)
                  Text(date, style: theme.textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The five AI actions with their current coin price.
class _ActionsGrid extends StatelessWidget {
  const _ActionsGrid({required this.onTap});

  final ValueChanged<AiJobType> onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CoinsCubit, CoinsState>(
      buildWhen: (a, b) => a.wallet?.costs != b.wallet?.costs,
      builder: (context, coins) {
        final wallet = coins.wallet;
        Widget tile(AiJobType type, {bool wide = false}) => _ActionTile(
          type: type,
          cost: wallet?.costOf(type.key),
          wide: wide,
          onTap: () => onTap(type),
        );
        return Column(
          children: [
            tile(AiJobType.studyPack, wide: true),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: tile(AiJobType.examQuestions)),
                const SizedBox(width: 12),
                Expanded(child: tile(AiJobType.quiz)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: tile(AiJobType.explain)),
                const SizedBox(width: 12),
                Expanded(child: tile(AiJobType.solve)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.type,
    required this.cost,
    required this.onTap,
    this.wide = false,
  });

  final AiJobType type;
  final int? cost;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = AiTypeStyle.of(type);
    final costChip = cost == null
        ? const SizedBox.shrink()
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CoinIcon(size: 14),
                const SizedBox(width: 4),
                Text(
                  cost == 0 ? l10n.coinsFree : '$cost',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          );

    // The shadow sits outside the Material: an Ink shadow is clipped to the
    // Material's rectangle and leaves square corners behind the card.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: style.color.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Ink(
            height: wide ? 108 : 132,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: style.gradient,
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: wide
                ? Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(style.icon, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type.title(l10n),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              type.subtitle(l10n),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      costChip,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(style.icon, color: Colors.white, size: 30),
                          const Spacer(),
                          costChip,
                        ],
                      ),
                      const Spacer(),
                      Text(
                        type.title(l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        type.subtitle(l10n),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HubEmptyPacks extends StatelessWidget {
  const _HubEmptyPacks();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.hourglass_empty_rounded, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            l10n.aiNoNotesYet,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(l10n.aiNoNotesYetHint),
        ],
      ),
    );
  }
}

bool _looksArabic(String text) => RegExp(r'[\u0600-\u06FF]').hasMatch(text);
