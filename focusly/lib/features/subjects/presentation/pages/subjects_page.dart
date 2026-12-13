import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/subject_style.dart';
import '../../data/models/subject_model.dart';
import '../cubit/subjects_cubit.dart';
import '../widgets/subject_style_pickers.dart';

/// Lists the user's subjects. With [kind] 'skill' it lists their skill
/// courses instead ("learn a new skill"), shown after a one-time intro.
class SubjectsPage extends StatelessWidget {
  const SubjectsPage({this.kind = 'academic', super.key});

  final String kind;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SubjectsCubit(kind: kind)..loadSubjects(),
      child: kind == 'skill'
          ? const _SkillsIntroGate(child: _SubjectsView())
          : const _SubjectsView(),
    );
  }
}

/// Shows the skills intro the first time, then the skills list.
class _SkillsIntroGate extends StatefulWidget {
  const _SkillsIntroGate({required this.child});

  final Widget child;

  @override
  State<_SkillsIntroGate> createState() => _SkillsIntroGateState();
}

class _SkillsIntroGateState extends State<_SkillsIntroGate> {
  static const _seenKey = 'skills_intro_seen';
  bool? _seen;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) setState(() => _seen = prefs.getBool(_seenKey) ?? false);
    });
  }

  Future<void> _finish() async {
    setState(() => _seen = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenKey, true);
  }

  @override
  Widget build(BuildContext context) {
    final seen = _seen;
    if (seen == null) return const Scaffold();
    if (seen) return widget.child;
    return _SkillsIntro(onStart: _finish);
  }
}

class _SkillsIntro extends StatelessWidget {
  const _SkillsIntro({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final points = [
      (Icons.checklist_rounded, l10n.skillsIntroLessons),
      (Icons.event_available_rounded, l10n.skillsIntroSchedule),
      (Icons.auto_awesome_rounded, l10n.skillsIntroAi),
      (Icons.emoji_events_rounded, l10n.skillsIntroPoints),
    ];

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  Center(
                    child: Container(
                      height: 112,
                      width: 112,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(34),
                      ),
                      child: const Icon(
                        Icons.rocket_launch_rounded,
                        color: Colors.white,
                        size: 54,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.skillsIntroTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.skillsIntroBody,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 28),
                  for (final (icon, text) in points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Container(
                            height: 44,
                            width: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(icon, color: AppColors.primary),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              text,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onStart,
                  child: Text(l10n.skillsIntroStart),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<SubjectsCubit, SubjectsState>(
      listener: (context, state) {
        if (state.feedbackType == SubjectsFeedbackType.none ||
            state.feedbackMessage == null) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.feedbackMessage!),
            behavior: SnackBarBehavior.floating,
          ),
        );

        context.read<SubjectsCubit>().clearFeedback();
      },
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        final isSkills = context.read<SubjectsCubit>().isSkills;
        final countLabel = isSkills
            ? l10n.skillsActiveCount(state.subjects.length)
            : l10n.subjectsActiveCount(state.subjects.length);

        return Scaffold(
          appBar: AppBar(
            title: Text(isSkills ? l10n.skillsTitle : l10n.subjectsTitle),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: state.isSaving
                ? null
                : () => _openEditorSheet(context),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: Text(isSkills ? l10n.skillsNewSkill : l10n.subjectsNewSubject),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: isDark
                        ? AppColors.darkGradient
                        : AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSkills ? l10n.skillsHeroTitle : l10n.subjectsHeroTitle,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isSkills
                            ? l10n.skillsHeroSubtitle
                            : l10n.subjectsHeroSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.86),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          countLabel,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<SubjectsCubit>().loadSubjects(),
                  child: _buildBody(context, state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, SubjectsState state) {
    final l10n = AppLocalizations.of(context);
    final isSkills = context.read<SubjectsCubit>().isSkills;

    if (state.isLoading && state.subjects.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null && state.subjects.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _SubjectsEmptyState(
            title: l10n.subjectsLoadErrorTitle,
            description: state.errorMessage!,
            actionLabel: l10n.commonRetry,
            onPressed: () => context.read<SubjectsCubit>().loadSubjects(),
          ),
        ],
      );
    }

    if (state.subjects.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _SubjectsEmptyState(
            title: isSkills ? l10n.skillsEmptyTitle : l10n.subjectsEmptyTitle,
            description: isSkills
                ? l10n.skillsEmptyDescription
                : l10n.subjectsEmptyDescription,
            actionLabel:
                isSkills ? l10n.skillsCreateSkill : l10n.subjectsCreateSubject,
            icon: isSkills
                ? Icons.rocket_launch_rounded
                : Icons.menu_book_rounded,
            onPressed: () => _openEditorSheet(context),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: state.subjects.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final subject = state.subjects[index];
        return _SubjectCard(
          subject: subject,
          onTap: () => context.push('/subjects/${subject.id}'),
          onEdit: () => _openEditorSheet(context, subject: subject),
          onDelete: () => _confirmDelete(context, subject),
        );
      },
    );
  }

  Future<void> _openEditorSheet(
    BuildContext context, {
    SubjectModel? subject,
  }) async {
    final cubit = context.read<SubjectsCubit>();
    final draft = await showModalBottomSheet<_SubjectDraft>(
      context: context,
      isScrollControlled: true,
      // A tall form must stop below the status bar.
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _SubjectEditorSheet(
        subject: subject,
        isSkill: cubit.isSkills,
      ),
    );

    if (draft == null || !context.mounted) return;

    if (subject == null) {
      await cubit.createSubject(
        name: draft.name,
        color: draft.colorHex,
        icon: draft.iconKey,
        dailyTargetMinutes: draft.dailyTargetMinutes,
        goalType: draft.goalType,
        goalDays: draft.goalDays,
        description: draft.description,
      );
      return;
    }

    await cubit.updateSubject(
      id: subject.id,
      name: draft.name,
      color: draft.colorHex,
      icon: draft.iconKey,
      dailyTargetMinutes: draft.dailyTargetMinutes,
      goalType: draft.goalType,
      goalDays: draft.goalDays,
      description: draft.description,
    );
  }

  Future<void> _confirmDelete(BuildContext context, SubjectModel subject) async {
    final l10n = AppLocalizations.of(context);
    final isSkills = context.read<SubjectsCubit>().isSkills;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isSkills ? l10n.skillsArchiveTitle : l10n.subjectsArchiveTitle,
          ),
          content: Text(
            isSkills
                ? l10n.skillsArchiveMessage(subject.name)
                : l10n.subjectsArchiveMessage(subject.name),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.subjectsArchive),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true && context.mounted) {
      await context.read<SubjectsCubit>().deleteSubject(subject.id);
    }
  }

}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.subject,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final SubjectModel subject;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = SubjectPalette.resolveColor(subject.color);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Ink(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        SubjectIconCatalog.iconForKey(subject.icon),
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subject.name,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subject.isSkill &&
                                    (subject.description ?? '').isNotEmpty
                                ? subject.description!
                                : subject.goalType == 'weekly'
                                    ? l10n.subjectsWeeklyTargetLabel(
                                        subject.dailyTargetMinutes,
                                      )
                                    : l10n.subjectsDailyTargetLabel(
                                        subject.dailyTargetMinutes,
                                      ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          onEdit();
                        } else {
                          onDelete();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(l10n.commonEdit),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(l10n.subjectsArchive),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.subjectsProgressLabel,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      l10n.subjectsPercentValue(subject.progressPercent),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (subject.progressPercent.clamp(0, 100)) / 100,
                    minHeight: 10,
                    backgroundColor: accentColor.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(accentColor),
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

class _SubjectsEmptyState extends StatelessWidget {
  const _SubjectsEmptyState({
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onPressed,
    this.icon = Icons.menu_book_rounded,
  });

  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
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
            height: 72,
            width: 72,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectEditorSheet extends StatefulWidget {
  const _SubjectEditorSheet({this.subject, this.isSkill = false});

  final SubjectModel? subject;
  final bool isSkill;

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
    _nameController = TextEditingController(text: widget.subject?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.subject?.description ?? '',
    );
    _dailyTargetMinutes = (widget.subject?.dailyTargetMinutes ?? 60).toDouble();
    _selectedColorHex =
        widget.subject?.color ?? SubjectPalette.options.first.hex;
    _selectedIconKey = widget.subject?.icon ?? SubjectIconCatalog.options.first.key;
    _goalType = widget.subject?.goalType == 'weekly' ? 'weekly' : 'daily';
    _goalDays = List<int>.from(widget.subject?.goalDays ?? const []);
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
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.subject != null;
    final isSkill = widget.isSkill;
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
                  isSkill
                      ? (isEditing
                          ? l10n.skillsEditSkill
                          : l10n.skillsCreateSkill)
                      : (isEditing
                          ? l10n.subjectsEditSubject
                          : l10n.subjectsCreateSubject),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isSkill
                      ? l10n.skillsEditorSubtitle
                      : l10n.subjectsEditorSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: isSkill
                        ? l10n.skillsNameLabel
                        : l10n.subjectsSubjectNameLabel,
                    hintText: isSkill
                        ? l10n.skillsNameHint
                        : l10n.subjectsSubjectNameHint,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.subjectsNameRequired;
                    }
                    if (value.trim().length < 2) {
                      return l10n.subjectsNameTooShort;
                    }
                    return null;
                  },
                ),
                if (isSkill) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 1000,
                    textInputAction: TextInputAction.newline,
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
                _GoalTypeToggle(
                  goalType: _goalType,
                  isDark: isDark,
                  onChanged: (value) => setState(() => _goalType = value),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.subjectsDailyTarget,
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
                if (_goalType == 'weekly') ...[
                  const SizedBox(height: 8),
                  _GoalDaysPicker(
                    selectedDays: _goalDays,
                    isDark: isDark,
                    onToggle: _toggleGoalDay,
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(
                      isEditing
                          ? l10n.subjectsSaveChanges
                          : isSkill
                              ? l10n.skillsCreateSkill
                              : l10n.subjectsCreateSubject,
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
        // Only skills have a description; null leaves it untouched.
        description: widget.isSkill ? _descriptionController.text.trim() : null,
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
  final String goalType;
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

  final List<int> selectedDays;
  final bool isDark;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final narrowWeekday = DateFormat('EEEEE', locale);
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
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? Colors.white
                      : (isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

