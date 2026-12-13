import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/subject_style.dart';
import '../../../ai/data/models/ai_artifact_model.dart';
import '../../../ai/data/models/ai_models.dart';
import '../../../ai/presentation/pages/ai_create_page.dart';
import '../../../ai/presentation/pages/ai_artifact_viewer_page.dart';
import '../../../ai/presentation/widgets/ai_type_style.dart';
import '../../../coins/data/models/coin_models.dart';
import '../../../coins/presentation/cubit/coins_cubit.dart';
import '../../../coins/presentation/widgets/coin_widgets.dart';
import '../../../planner/presentation/widgets/subject_planner_section.dart';
import '../widgets/subject_style_pickers.dart';
import '../widgets/subject_study_schedule_section.dart';
import '../../data/models/chapter_model.dart';
import '../../data/models/subject_model.dart';
import '../cubit/subject_detail_cubit.dart';

/// Opens the native file picker limited to PDFs and returns the picked path.
Future<String?> _pickPdfPath() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['pdf'],
    withData: false,
  );
  return result?.files.single.path;
}

class SubjectDetailPage extends StatelessWidget {
  const SubjectDetailPage({required this.subjectId, super.key});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final coins = context.read<CoinsCubit>();
        return SubjectDetailCubit(onWalletChanged: () => coins.refreshWallet())
          ..load(subjectId);
      },
      child: const _SubjectDetailView(),
    );
  }
}

class _SubjectDetailView extends StatelessWidget {
  const _SubjectDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SubjectDetailCubit, SubjectDetailState>(
      listener: (context, state) {
        final shortfall = state.insufficientCoins;
        if (state.feedbackType == SubjectDetailFeedbackType.insufficientCoins &&
            shortfall != null) {
          context.read<SubjectDetailCubit>().clearFeedback();
          showInsufficientCoinsSheet(context, shortfall);
          return;
        }
        if (state.feedbackType == SubjectDetailFeedbackType.none ||
            state.feedbackMessage == null) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.feedbackMessage!),
            behavior: SnackBarBehavior.floating,
          ),
        );

        context.read<SubjectDetailCubit>().clearFeedback();
      },
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        final subject = state.subject;
        final progress = state.progress;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isSkill = subject?.isSkill ?? false;

        return Scaffold(
          appBar: AppBar(
            title: Text(subject?.name ?? l10n.subjectsDetailTitle),
            actions: [
              if (subject != null)
                IconButton(
                  onPressed: () => _openSubjectEditor(context, subject),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          floatingActionButton: subject == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: state.isSaving
                      ? null
                      : () => _openChapterEditor(context),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    isSkill ? l10n.skillsAddLesson : l10n.subjectsAddChapter,
                  ),
                ),
          body: state.isLoading && subject == null
              ? const Center(child: CircularProgressIndicator())
              : state.errorMessage != null && subject == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          state.errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () =>
                          context.read<SubjectDetailCubit>().load(subject!.id),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                        children: [
                          if (subject != null) ...[
                            _SubjectOverviewCard(
                              subject: subject,
                              progressPercent: progress?.progressPercent ?? 0,
                              chaptersCompleted:
                                  progress?.chaptersCompleted ?? 0,
                              chaptersTotal: progress?.chaptersTotal ?? 0,
                            ),
                            const SizedBox(height: 16),
                            if (isSkill)
                              _SkillAiToolsCard(subjectId: subject.id)
                            else
                              _SubjectAiCard(
                                isAnalyzing: state.isAnalyzingSubject,
                                onUpload: () =>
                                    _pickAndAnalyzeSubjectPdf(context),
                                onView: () => _openSubjectMaterials(context),
                              ),
                            // The planner holds the parent's own tasks, so a
                            // child's subject shows its timetable only.
                            if (subject.childId == null) ...[
                              const SizedBox(height: 24),
                              SubjectPlannerSection(
                                subjectId: subject.id,
                                accentColor: SubjectPalette.resolveColor(
                                  subject.color,
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            SubjectStudyScheduleSection(
                              subjectId: subject.id,
                              childId: subject.childId,
                              accentColor: SubjectPalette.resolveColor(
                                subject.color,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              isSkill
                                  ? l10n.skillsLessonsHeader
                                  : l10n.subjectsChaptersHeader,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isSkill
                                  ? l10n.skillsLessonsSubtitle
                                  : l10n.subjectsChaptersSubtitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          if (state.chapters.isEmpty)
                            _SubjectEmptyChapters(
                              isSkill: isSkill,
                              onPressed: () => _openChapterEditor(context),
                            )
                          else
                            ...state.chapters.map(
                              (chapter) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _ChapterTile(
                                  chapter: chapter,
                                  isAnalyzing: state.analyzingChapterIds
                                      .contains(chapter.id),
                                  onChanged: (value) {
                                    context
                                        .read<SubjectDetailCubit>()
                                        .toggleChapter(
                                          chapter,
                                          value ?? false,
                                        );
                                  },
                                  onEdit: () => _openChapterEditor(
                                    context,
                                    chapter: chapter,
                                  ),
                                  onOpenMaterials: () => _openChapterMaterials(
                                    context,
                                    chapter,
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

  Future<void> _openChapterEditor(
    BuildContext context, {
    ChapterModel? chapter,
  }) async {
    // New chapters can attach a PDF for AI analysis; editing only renames.
    final isSkill =
        context.read<SubjectDetailCubit>().state.subject?.isSkill ?? false;
    if (chapter == null) {
      final draft = await showModalBottomSheet<_ChapterDraft>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => _ChapterCreateSheet(isSkill: isSkill),
      );

      if (draft == null || !context.mounted) return;

      await context.read<SubjectDetailCubit>().createChapter(
            draft.title,
            pdfPath: draft.pdfPath,
            language: draft.options.language,
            detailLevel: draft.options.detailLevel,
          );
      return;
    }

    final l10n = AppLocalizations.of(context);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _TextEditorSheet(
        title: l10n.subjectsEditChapter,
        hintText: isSkill
            ? l10n.skillsLessonTitleLabel
            : l10n.subjectsChapterTitleLabel,
        initialValue: chapter.title,
        submitLabel: l10n.subjectsSaveChanges,
      ),
    );

    if (result == null || !context.mounted) return;

    await context.read<SubjectDetailCubit>().renameChapter(
          chapterId: chapter.id,
          title: result,
        );
  }

  Future<void> _openChapterMaterials(
    BuildContext context,
    ChapterModel chapter,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SubjectDetailCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final artifacts = _studyPackOnly(await cubit.loadChapterArtifacts(chapter.id));
    if (!context.mounted) return;

    if (artifacts.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.subjectsNoMaterials),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => AiArtifactViewerPage(
          artifacts: artifacts,
          subjectName: cubit.state.subject?.name,
        ),
      ),
    );
  }

  Future<void> _openSubjectMaterials(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SubjectDetailCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final artifacts = _studyPackOnly(await cubit.loadSubjectArtifacts());
    if (!context.mounted) return;

    if (artifacts.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.subjectsNoMaterials),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => AiArtifactViewerPage(
          artifacts: artifacts,
          subjectName: cubit.state.subject?.name,
        ),
      ),
    );
  }

  Future<void> _pickAndAnalyzeSubjectPdf(BuildContext context) async {
    final cubit = context.read<SubjectDetailCubit>();
    // Check the wallet before the upload so nobody waits on a file the
    // server would refuse to analyze. The server checks again on submit.
    if (!await ensureCoinsFor(context, AiFeature.studyPack)) return;
    final path = await _pickPdfPath();
    if (path == null || !context.mounted) return;

    final options = await showModalBottomSheet<_AiAnalysisOptions>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PdfAnalysisOptionsSheet(
        fileName: path.split(RegExp(r'[\\/]+')).last,
      ),
    );
    if (options == null || !context.mounted) return;

    await cubit.analyzeSubjectPdf(
      pdfPath: path,
      language: options.language,
      detailLevel: options.detailLevel,
    );
  }

  Future<void> _openSubjectEditor(
    BuildContext context,
    SubjectModel subject,
  ) async {
    final draft = await showModalBottomSheet<_SubjectDraft>(
      context: context,
      isScrollControlled: true,
      // A tall form must stop below the status bar.
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _SubjectEditorSheet(subject: subject),
    );

    if (draft == null || !context.mounted) return;

    await context.read<SubjectDetailCubit>().updateSubject(
          name: draft.name,
          color: draft.colorHex,
          icon: draft.iconKey,
          dailyTargetMinutes: draft.dailyTargetMinutes,
          goalType: draft.goalType,
          goalDays: draft.goalDays,
          description: draft.description,
        );
  }
}

class _SubjectOverviewCard extends StatelessWidget {
  const _SubjectOverviewCard({
    required this.subject,
    required this.progressPercent,
    required this.chaptersCompleted,
    required this.chaptersTotal,
  });

  final SubjectModel subject;
  final int progressPercent;
  final int chaptersCompleted;
  final int chaptersTotal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = SubjectPalette.resolveColor(subject.color);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  SubjectIconCatalog.iconForKey(subject.icon),
                  color: accentColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    if (subject.isSkill &&
                        (subject.description ?? '').isNotEmpty) ...[
                      Text(
                        subject.description!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      subject.goalType == 'weekly'
                          ? l10n.subjectsMinutesPlannedWeekly(
                              subject.dailyTargetMinutes,
                            )
                          : l10n.subjectsMinutesPlannedDaily(
                              subject.dailyTargetMinutes,
                            ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _OverviewStat(
                  label: l10n.subjectsProgressLabel,
                  value: l10n.subjectsPercentValue(progressPercent),
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OverviewStat(
                  label: subject.isSkill
                      ? l10n.skillsLessonsDone
                      : l10n.subjectsChaptersDone,
                  value: '$chaptersCompleted/$chaptersTotal',
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (progressPercent.clamp(0, 100)) / 100,
              minHeight: 12,
              backgroundColor: accentColor.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewStat extends StatelessWidget {
  const _OverviewStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
        ],
      ),
    );
  }
}

class _SubjectEmptyChapters extends StatelessWidget {
  const _SubjectEmptyChapters({required this.onPressed, this.isSkill = false});

  final VoidCallback onPressed;
  final bool isSkill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.checklist_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isSkill ? l10n.skillsNoLessonsTitle : l10n.subjectsNoChaptersTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            isSkill
                ? l10n.skillsNoLessonsDescription
                : l10n.subjectsNoChaptersDescription,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              child: Text(
                isSkill
                    ? l10n.skillsAddFirstLesson
                    : l10n.subjectsAddFirstChapter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.chapter,
    required this.isAnalyzing,
    required this.onChanged,
    required this.onEdit,
    required this.onOpenMaterials,
  });

  final ChapterModel chapter;
  final bool isAnalyzing;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onEdit;
  final VoidCallback onOpenMaterials;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final subtitle = isAnalyzing
        ? l10n.subjectsAnalyzingPdf
        : (chapter.completed
            ? l10n.subjectsChapterCompleted
            : l10n.subjectsChapterInProgress);

    return Material(
      color: isDark ? AppColors.surfaceDark : Colors.white,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Checkbox(
          value: chapter.completed,
          onChanged: onChanged,
          activeColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        title: Text(
          chapter.title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                decoration:
                    chapter.completed ? TextDecoration.lineThrough : null,
              ),
        ),
        subtitle: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isAnalyzing
                    ? AppColors.primary
                    : (chapter.completed
                        ? AppColors.secondary
                        : (isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight)),
              ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAnalyzing)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                tooltip: l10n.subjectsAiStudyMaterialsTooltip,
                onPressed: onOpenMaterials,
                icon: const Icon(Icons.auto_awesome_outlined),
                color: AppColors.primary,
              ),
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

/// AI Studio entry for a skill course: every AI tool, opened for this skill.
class _SkillAiToolsCard extends StatelessWidget {
  const _SkillAiToolsCard({required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                l10n.skillsAiToolsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.skillsAiToolsSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in AiJobType.values)
                _SkillAiToolChip(
                  type: type,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          AiCreatePage(type: type, subjectId: subjectId),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkillAiToolChip extends StatelessWidget {
  const _SkillAiToolChip({required this.type, required this.onTap});

  final AiJobType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = AiTypeStyle.of(type);

    return Material(
      color: style.color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(style.icon, color: style.color, size: 18),
              const SizedBox(width: 6),
              Text(
                type.title(l10n),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: style.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectAiCard extends StatelessWidget {
  const _SubjectAiCard({
    required this.isAnalyzing,
    required this.onUpload,
    required this.onView,
  });

  final bool isAnalyzing;
  final VoidCallback onUpload;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.subjectsAiCardTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.subjectsAiCardSubtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isAnalyzing ? null : onUpload,
                  icon: isAnalyzing
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.upload_file_rounded, size: 18),
                  label: Text(
                    isAnalyzing
                        ? l10n.subjectsAnalyzing
                        : l10n.subjectsUploadPdf,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onView,
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(l10n.subjectsView),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChapterDraft {
  const _ChapterDraft({
    required this.title,
    required this.options,
    this.pdfPath,
  });

  final String title;
  final String? pdfPath;
  final _AiAnalysisOptions options;
}

class _ChapterCreateSheet extends StatefulWidget {
  const _ChapterCreateSheet({this.isSkill = false});

  final bool isSkill;

  @override
  State<_ChapterCreateSheet> createState() => _ChapterCreateSheetState();
}

class _ChapterCreateSheetState extends State<_ChapterCreateSheet> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _pdfPath;
  String _language = _AiAnalysisOptions.defaults.language;
  String _detailLevel = _AiAnalysisOptions.defaults.detailLevel;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    if (!await ensureCoinsFor(context, AiFeature.studyPack)) return;
    final path = await _pickPdfPath();
    if (path == null || !mounted) return;
    setState(() => _pdfPath = path);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _ChapterDraft(
        title: _controller.text.trim(),
        pdfPath: _pdfPath,
        options: _AiAnalysisOptions(
          language: _language,
          detailLevel: _detailLevel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fileName = _pdfPath?.split(RegExp(r'[\\/]+')).last;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isSkill
                      ? l10n.skillsAddLesson
                      : l10n.subjectsAddChapter,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: widget.isSkill
                        ? l10n.skillsLessonTitleLabel
                        : l10n.subjectsChapterTitleLabel,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.subjectsFieldRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickPdf,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _pdfPath == null
                              ? Icons.upload_file_rounded
                              : Icons.picture_as_pdf_rounded,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            fileName ?? l10n.subjectsAttachPdfHint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        if (_pdfPath != null)
                          IconButton(
                            onPressed: () => setState(() => _pdfPath = null),
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_pdfPath != null) ...[
                  const SizedBox(height: 18),
                  _AnalysisOptionControls(
                    language: _language,
                    detailLevel: _detailLevel,
                    onLanguage: (v) => setState(() => _language = v),
                    onDetailLevel: (v) => setState(() => _detailLevel = v),
                  ),
                  const SizedBox(height: 14),
                  const CoinCostNote(feature: AiFeature.studyPack),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(
                      widget.isSkill
                          ? l10n.skillsAddLesson
                          : l10n.subjectsAddChapter,
                    ),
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

class _AnalysisOption {
  const _AnalysisOption(this.value, this.label);

  final String value;
  final String label;
}

class _AiAnalysisOptions {
  const _AiAnalysisOptions({required this.language, required this.detailLevel});

  final String language;
  final String detailLevel;

  static const _AiAnalysisOptions defaults =
      _AiAnalysisOptions(language: 'auto', detailLevel: 'medium');

  static const List<_AnalysisOption> languages = [
    _AnalysisOption('auto', 'Auto'),
    _AnalysisOption('ar', 'العربية'),
    _AnalysisOption('en', 'English'),
  ];

  static const List<_AnalysisOption> lengths = [
    _AnalysisOption('short', 'Short'),
    _AnalysisOption('medium', 'Medium'),
    _AnalysisOption('long', 'Detailed'),
  ];
}

/// Language + summary-length pickers shared by the chapter and subject flows.
class _AnalysisOptionControls extends StatelessWidget {
  const _AnalysisOptionControls({
    required this.language,
    required this.detailLevel,
    required this.onLanguage,
    required this.onDetailLevel,
  });

  final String language;
  final String detailLevel;
  final ValueChanged<String> onLanguage;
  final ValueChanged<String> onDetailLevel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, l10n.subjectsLanguageLabel),
        const SizedBox(height: 8),
        _ChipRow(
          options: _AiAnalysisOptions.languages,
          selected: language,
          onSelected: onLanguage,
        ),
        const SizedBox(height: 16),
        _label(context, l10n.subjectsSummaryLengthLabel),
        const SizedBox(height: 8),
        _ChipRow(
          options: _AiAnalysisOptions.lengths,
          selected: detailLevel,
          onSelected: onDetailLevel,
        ),
      ],
    );
  }

  Widget _label(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .titleSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

/// Language names stay in their own script; the rest follow the app language.
String _labelFor(AppLocalizations l10n, _AnalysisOption option) =>
    switch (option.value) {
      'auto' => l10n.subjectsAnalysisLanguageAuto,
      'short' => l10n.subjectsLengthShort,
      'medium' => l10n.subjectsLengthMedium,
      'long' => l10n.subjectsLengthDetailed,
      _ => option.label,
    };

class _ChipRow extends StatelessWidget {
  const _ChipRow({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<_AnalysisOption> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = option.value == selected;
        return ChoiceChip(
          label: Text(_labelFor(AppLocalizations.of(context), option)),
          selected: isSelected,
          showCheckmark: false,
          onSelected: (_) => onSelected(option.value),
          backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
          selectedColor: AppColors.primary.withValues(alpha: 0.14),
          labelStyle: TextStyle(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.primary
                : (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Bottom sheet shown after picking a subject-level PDF, to choose options.
class _PdfAnalysisOptionsSheet extends StatefulWidget {
  const _PdfAnalysisOptionsSheet({required this.fileName});

  final String fileName;

  @override
  State<_PdfAnalysisOptionsSheet> createState() =>
      _PdfAnalysisOptionsSheetState();
}

class _PdfAnalysisOptionsSheetState extends State<_PdfAnalysisOptionsSheet> {
  String _language = _AiAnalysisOptions.defaults.language;
  String _detailLevel = _AiAnalysisOptions.defaults.detailLevel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.subjectsAnalyzePdfTitle,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.picture_as_pdf_rounded,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _AnalysisOptionControls(
              language: _language,
              detailLevel: _detailLevel,
              onLanguage: (v) => setState(() => _language = v),
              onDetailLevel: (v) => setState(() => _detailLevel = v),
            ),
            const SizedBox(height: 18),
            const CoinCostNote(feature: AiFeature.studyPack),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(
                  _AiAnalysisOptions(
                    language: _language,
                    detailLevel: _detailLevel,
                  ),
                ),
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: Text(l10n.subjectsAnalyzeWithAi),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextEditorSheet extends StatefulWidget {
  const _TextEditorSheet({
    required this.title,
    required this.hintText,
    required this.initialValue,
    required this.submitLabel,
  });

  final String title;
  final String hintText;
  final String initialValue;
  final String submitLabel;

  @override
  State<_TextEditorSheet> createState() => _TextEditorSheetState();
}

class _TextEditorSheetState extends State<_TextEditorSheet> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: widget.hintText,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.subjectsFieldRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(widget.submitLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text.trim());
  }
}

class _SubjectEditorSheet extends StatefulWidget {
  const _SubjectEditorSheet({required this.subject});

  final SubjectModel subject;

  @override
  State<_SubjectEditorSheet> createState() => _SubjectEditorSheetState();
}

class _SubjectEditorSheetState extends State<_SubjectEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late double _dailyTargetMinutes;
  late String _selectedColorHex;
  late String _selectedIconKey;
  late String _goalType;
  late List<int> _goalDays;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.subject.name);
    _descriptionController = TextEditingController(
      text: widget.subject.description ?? '',
    );
    _dailyTargetMinutes = widget.subject.dailyTargetMinutes.toDouble();
    _selectedColorHex =
        widget.subject.color ?? SubjectPalette.options.first.hex;
    _selectedIconKey =
        widget.subject.icon ?? SubjectIconCatalog.options.first.key;
    _goalType = widget.subject.goalType == 'weekly' ? 'weekly' : 'daily';
    _goalDays = List<int>.from(widget.subject.goalDays);
  }

  void _toggleGoalDay(int day) {
    setState(() {
      if (_goalDays.contains(day)) {
        _goalDays.remove(day);
      } else {
        _goalDays.add(day);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.subject.isSkill
                      ? l10n.skillsEditSkill
                      : l10n.subjectsEditSubject,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.subjectsEditSubjectSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: widget.subject.isSkill
                        ? l10n.skillsNameLabel
                        : l10n.subjectsSubjectNameLabel,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.subjectsNameRequired;
                    }
                    return null;
                  },
                ),
                if (widget.subject.isSkill) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 1000,
                    decoration: InputDecoration(
                      labelText: l10n.skillsDescriptionLabel,
                      hintText: l10n.skillsDescriptionHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  l10n.subjectsColorLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                SubjectColorPicker(
                  selectedHex: _selectedColorHex,
                  onSelected: (hex) => setState(() => _selectedColorHex = hex),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.subjectsIconLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                SubjectIconPicker(
                  selectedKey: _selectedIconKey,
                  onSelected: (key) => setState(() => _selectedIconKey = key),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.subjectsGoalTypeLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                _GoalTypeToggle(
                  goalType: _goalType,
                  isDark: isDark,
                  onChanged: (value) => setState(() => _goalType = value),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _goalType == 'weekly'
                          ? l10n.subjectsGoalTarget
                          : l10n.subjectsDailyTarget,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      l10n.subjectsMinutesValue(_dailyTargetMinutes.round()),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
                Slider(
                  value: _dailyTargetMinutes,
                  min: 15,
                  max: 240,
                  divisions: 15,
                  label: l10n.subjectsMinutesValue(_dailyTargetMinutes.round()),
                  onChanged: (value) => setState(() => _dailyTargetMinutes = value),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.subjectsGoalDaysLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                _GoalDaysPicker(
                  selectedDays: _goalDays,
                  isDark: isDark,
                  onToggle: _toggleGoalDay,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.subjectsGoalDaysHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(l10n.subjectsSaveChanges),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _SubjectDraft(
        name: _nameController.text.trim(),
        colorHex: _selectedColorHex,
        iconKey: _selectedIconKey,
        dailyTargetMinutes: _dailyTargetMinutes.round(),
        goalType: _goalType,
        goalDays: (_goalDays.toList()..sort()),
        description: widget.subject.isSkill
            ? _descriptionController.text.trim()
            : null,
      ),
    );
  }
}

class _SubjectDraft {
  const _SubjectDraft({
    required this.name,
    required this.colorHex,
    required this.iconKey,
    required this.dailyTargetMinutes,
    required this.goalType,
    required this.goalDays,
    this.description,
  });

  final String name;
  final String colorHex;
  final String iconKey;
  final int dailyTargetMinutes;
  final String goalType; // 'daily' | 'weekly'
  final List<int> goalDays;
  final String? description;
}

class _GoalTypeToggle extends StatelessWidget {
  const _GoalTypeToggle({
    required this.goalType,
    required this.isDark,
    required this.onChanged,
  });

  final String goalType;
  final bool isDark;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          _segment(l10n.subjectsGoalDaily, 'daily'),
          _segment(l10n.subjectsGoalWeekly, 'weekly'),
        ],
      ),
    );
  }

  Widget _segment(String label, String value) {
    final selected = goalType == value;
    return Expanded(
      child: GestureDetector(
        onTap: selected ? null : () => onChanged(value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected
                  ? Colors.white
                  : (isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalDaysPicker extends StatelessWidget {
  const _GoalDaysPicker({
    required this.selectedDays,
    required this.isDark,
    required this.onToggle,
  });

  final List<int> selectedDays; // 0=Sun..6=Sat
  final bool isDark;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final narrowWeekday = DateFormat('EEEEE', locale);
    // 2024-01-07 is a Sunday; offsetting by index yields Sun..Sat (0..6).
    final labels = List.generate(
      7,
      (index) => narrowWeekday.format(DateTime(2024, 1, 7 + index)),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final isSelected = selectedDays.contains(index);
        return GestureDetector(
          onTap: () => onToggle(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.surfaceDark : Colors.white),
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
            ),
            child: Center(
              child: Text(
                labels[index],
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : (isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// The study-pack viewer shows summary / flashcards / questions only; quizzes,
/// exams and explanations live in the AI hub.
List<AiArtifactModel> _studyPackOnly(List<AiArtifactModel> artifacts) {
  const kinds = {'summary', 'flashcards', 'questions'};
  return artifacts.where((a) => kinds.contains(a.kind)).toList();
}
