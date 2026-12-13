import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/subject_style.dart';
import '../../../schedules/data/models/schedule_model.dart';
import '../../../schedules/presentation/widgets/create_schedule_sheet.dart';
import '../../../subjects/data/models/subject_model.dart';
import '../../data/child_models.dart';
import '../cubit/child_detail_cubit.dart';
import '../widgets/child_editor_sheet.dart';
import 'children_page.dart' show ChildrenEmptyState;

/// Colors that tell a study session from a lesson in the timetable.
const Color studyEntryColor = AppColors.primary;
const Color lessonEntryColor = Color(0xFFF08C00);

class ChildDetailPage extends StatelessWidget {
  const ChildDetailPage({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChildDetailCubit(childId: childId)..load(),
      child: const _ChildDetailView(),
    );
  }
}

class _ChildDetailView extends StatefulWidget {
  const _ChildDetailView();

  @override
  State<_ChildDetailView> createState() => _ChildDetailViewState();
}

class _ChildDetailViewState extends State<_ChildDetailView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this)
    ..addListener(() {
      if (!_tabs.indexIsChanging) setState(() {});
    });

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  ChildDetailCubit get _cubit => context.read<ChildDetailCubit>();

  Future<void> _editChild(ChildModel child) async {
    final draft = await showChildEditorSheet(context, child: child);
    if (draft == null || !mounted) return;
    await _cubit.updateChild(
      name: draft.name,
      grade: draft.grade,
      color: draft.color,
    );
  }

  Future<void> _removeChild(ChildModel child) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.childrenRemoveTitle(child.name)),
        content: Text(l10n.childrenRemoveMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.childrenRemove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = await _cubit.removeChild();
    if (removed && mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.childrenRemoved(child.name)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    }
  }

  Future<void> _addSubject() async {
    final result = await showChildSubjectSheet(context);
    if (result == null || !mounted) return;
    await _cubit.addSubject(name: result.$1, color: result.$2);
  }

  Future<void> _openEntrySheet(
    ChildOverviewModel overview, {
    StudyScheduleModel? entry,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (overview.subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.childScheduleNeedsSubject),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _tabs.animateTo(0);
      return;
    }
    final cubit = _cubit;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider.value(
        value: cubit,
        child: BlocBuilder<ChildDetailCubit, ChildDetailState>(
          buildWhen: (a, b) => a.isSaving != b.isSaving,
          builder: (context, state) => CreateScheduleSheet(
            selectedDate: DateTime.now(),
            subjects: overview.subjects,
            initialSchedule: entry,
            weeklyTimetable: true,
            isSaving: state.isSaving,
            onSubmit: (values) async {
              final draft = ChildEntryDraft(
                subjectId: values.subjectId,
                title: values.title,
                startAt: values.startAt,
                endAt: values.endAt,
                daysOfWeek: values.daysOfWeek,
                reminderMinutesBefore: values.reminderMinutesBefore,
                reminderEnabled: values.reminderEnabled,
                entryType: values.entryType,
                location: values.location,
                teacherName: values.teacherName,
              );
              final ok = entry == null
                  ? await cubit.addEntry(draft)
                  : await cubit.updateEntry(entry.id, draft);
              if (ok && sheetContext.mounted) Navigator.pop(sheetContext);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _deleteEntry(StudyScheduleModel entry) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.childEntryDeleteTitle),
        content: Text(l10n.childEntryDeleteMessage(entry.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.childrenRemove),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _cubit.deleteEntry(entry.id);
  }

  Widget? _fab(ChildOverviewModel? overview, bool isSaving) {
    if (overview == null) return null;
    final l10n = AppLocalizations.of(context);
    switch (_tabs.index) {
      case 0:
        return FloatingActionButton.extended(
          onPressed: isSaving ? null : _addSubject,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.childAddSubject),
        );
      case 1:
        return FloatingActionButton.extended(
          onPressed: isSaving ? null : () => _openEntrySheet(overview),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.childAddEntry),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ChildDetailCubit, ChildDetailState>(
      listenWhen: (a, b) => b.feedback != null && a.feedback != b.feedback,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.feedback!),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _cubit.clearFeedback();
      },
      builder: (context, state) {
        final overview = state.overview;
        final child = overview?.child;
        return Scaffold(
          appBar: AppBar(
            title: Text(child?.name ?? l10n.childrenTitle),
            actions: [
              if (child != null) ...[
                IconButton(
                  tooltip: l10n.childrenEditorEditTitle,
                  onPressed: state.isSaving ? null : () => _editChild(child),
                  icon: const Icon(Icons.edit_outlined),
                ),
                PopupMenuButton<String>(
                  onSelected: (_) => _removeChild(child),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'remove',
                      child: Text(
                        l10n.childrenRemove,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ],
            ],
            bottom: overview == null
                ? null
                : TabBar(
                    controller: _tabs,
                    dividerColor:
                        Theme.of(context).brightness == Brightness.dark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                    tabs: [
                      Tab(text: l10n.childTabSubjects),
                      Tab(text: l10n.childTabSchedule),
                      Tab(text: l10n.childTabProgress),
                    ],
                  ),
          ),
          floatingActionButton: _fab(overview, state.isSaving),
          body: _body(state),
        );
      },
    );
  }

  Widget _body(ChildDetailState state) {
    final l10n = AppLocalizations.of(context);
    final overview = state.overview;
    if (overview == null) {
      if (state.errorMessage != null) {
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ChildrenEmptyState(
              icon: Icons.cloud_off_rounded,
              title: l10n.childrenLoadErrorTitle,
              description: state.errorMessage!,
              actionLabel: l10n.commonRetry,
              onPressed: () => _cubit.load(),
            ),
          ],
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    return TabBarView(
      controller: _tabs,
      children: [
        RefreshIndicator(
          onRefresh: () => _cubit.load(silent: true),
          child: _SubjectsTab(
            overview: overview,
            onAdd: _addSubject,
            onOpen: (subject) async {
              await context.push('/subjects/${subject.id}');
              if (mounted) await _cubit.load(silent: true);
            },
          ),
        ),
        RefreshIndicator(
          onRefresh: () => _cubit.load(silent: true),
          child: _TimetableTab(
            overview: overview,
            onAdd: () => _openEntrySheet(overview),
            onEdit: (entry) => _openEntrySheet(overview, entry: entry),
            onDelete: _deleteEntry,
          ),
        ),
        RefreshIndicator(
          onRefresh: () => _cubit.load(silent: true),
          child: _ProgressTab(
            overview: overview,
            isSaving: state.isSaving,
            onMarkDone: (entry) => _cubit.markDone(entry.id),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- subjects

class _SubjectsTab extends StatelessWidget {
  const _SubjectsTab({
    required this.overview,
    required this.onAdd,
    required this.onOpen,
  });

  final ChildOverviewModel overview;
  final VoidCallback onAdd;
  final ValueChanged<SubjectModel> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subjects = overview.subjects;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        _ChildHeader(overview: overview),
        const SizedBox(height: 16),
        if (subjects.isEmpty)
          ChildrenEmptyState(
            icon: Icons.menu_book_rounded,
            title: l10n.childSubjectsEmptyTitle,
            description: l10n.childSubjectsEmptyDescription(
              overview.child.name,
            ),
            actionLabel: l10n.childAddSubject,
            onPressed: onAdd,
          )
        else
          for (final subject in subjects) ...[
            _SubjectTile(subject: subject, onTap: () => onOpen(subject)),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _ChildHeader extends StatelessWidget {
  const _ChildHeader({required this.overview});

  final ChildOverviewModel overview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final child = overview.child;
    final secondary = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    return Row(
      children: [
        ChildAvatar(child: child, size: 56),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                child.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                [
                  if (child.grade != null) child.grade!,
                  l10n.childrenSubjectsCount(overview.subjects.length),
                ].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(color: secondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({required this.subject, required this.onTap});

  final SubjectModel subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = SubjectPalette.resolveColor(subject.color);
    return Material(
      color: isDark ? AppColors.cardDark : AppColors.cardLight,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.menu_book_rounded, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: subject.progressPercent / 100,
                        minHeight: 6,
                        color: color,
                        backgroundColor: color.withValues(alpha: 0.14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${subject.progressPercent}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- timetable

/// API weekdays (0=Sun..6=Sat) in the order the locale starts its week.
List<int> orderedWeekdays(BuildContext context) {
  final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  return List.generate(7, (i) => (first + i) % 7);
}

String weekdayName(BuildContext context, int apiWeekday) {
  final locale = Localizations.localeOf(context).toString();
  // 2024-01-07 was a Sunday.
  return DateFormat.EEEE(locale).format(DateTime(2024, 1, 7 + apiWeekday));
}

bool _occursOn(StudyScheduleModel entry, DateTime day) {
  final first = DateUtils.dateOnly(entry.startAt);
  final date = DateUtils.dateOnly(day);
  if (date.isBefore(first)) return false;
  if (entry.daysOfWeek.isEmpty) return DateUtils.isSameDay(first, date);
  return entry.daysOfWeek.contains(date.weekday % 7);
}

String _timeRange(BuildContext context, StudyScheduleModel entry) {
  final start = TimeOfDay.fromDateTime(entry.startAt).format(context);
  final end = entry.endAt;
  if (end == null) return start;
  return '$start – ${TimeOfDay.fromDateTime(end).format(context)}';
}

class _TimetableTab extends StatelessWidget {
  const _TimetableTab({
    required this.overview,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final ChildOverviewModel overview;
  final VoidCallback onAdd;
  final ValueChanged<StudyScheduleModel> onEdit;
  final ValueChanged<StudyScheduleModel> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subjects = {for (final s in overview.subjects) s.id: s};
    final schedules = overview.schedules;

    if (schedules.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          ChildrenEmptyState(
            icon: Icons.calendar_view_week_rounded,
            title: l10n.childScheduleEmptyTitle,
            description: overview.subjects.isEmpty
                ? l10n.childScheduleNeedsSubject
                : l10n.childScheduleEmptyDescription,
            actionLabel: l10n.childAddEntry,
            onPressed: onAdd,
          ),
        ],
      );
    }

    final todayApi = DateTime.now().weekday % 7;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Row(
          children: [
            _LegendDot(color: studyEntryColor, label: l10n.childEntryStudy),
            const SizedBox(width: 16),
            _LegendDot(color: lessonEntryColor, label: l10n.childEntryLesson),
          ],
        ),
        const SizedBox(height: 12),
        for (final day in orderedWeekdays(context)) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 8),
            child: Text(
              weekdayName(context, day),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: day == todayApi ? AppColors.primary : null,
              ),
            ),
          ),
          ...() {
            final entries =
                schedules
                    .where(
                      (s) => s.daysOfWeek.isEmpty
                          ? s.startAt.weekday % 7 == day
                          : s.daysOfWeek.contains(day),
                    )
                    .toList()
                  ..sort(
                    (a, b) => a.startMinuteOfDay.compareTo(b.startMinuteOfDay),
                  );
            if (entries.isEmpty) {
              return [
                Text(
                  l10n.childFreeDay,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
                ),
              ];
            }
            return [
              for (final entry in entries) ...[
                _EntryCard(
                  entry: entry,
                  subject: subjects[entry.subjectId],
                  onTap: () => onEdit(entry),
                  onDelete: () => onDelete(entry),
                ),
                const SizedBox(height: 8),
              ],
            ];
          }(),
        ],
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.subject,
    required this.onTap,
    this.onDelete,
    this.trailing,
  });

  final StudyScheduleModel entry;
  final SubjectModel? subject;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = entry.isLesson ? lessonEntryColor : studyEntryColor;
    final secondary = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final details = [
      if (subject != null && subject!.name != entry.title) subject!.name,
      if (entry.isLesson && entry.teacherName != null) entry.teacherName!,
      if (entry.isLesson && entry.location != null) entry.location!,
    ];
    return Material(
      color: color.withValues(alpha: isDark ? 0.16 : 0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadiusDirectional.horizontal(
                    start: Radius.circular(16),
                  ).resolve(Directionality.of(context)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            entry.isLesson
                                ? Icons.co_present_rounded
                                : Icons.menu_book_rounded,
                            size: 16,
                            color: color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            entry.isLesson
                                ? l10n.childEntryLesson
                                : l10n.childEntryStudy,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _timeRange(context, entry),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          details.join(' · '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: secondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Center(child: trailing),
                )
              else if (onDelete != null)
                IconButton(
                  tooltip: l10n.childEntryDeleteTitle,
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline_rounded, color: secondary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- progress

class _ProgressTab extends StatelessWidget {
  const _ProgressTab({
    required this.overview,
    required this.isSaving,
    required this.onMarkDone,
  });

  final ChildOverviewModel overview;
  final bool isSaving;
  final ValueChanged<StudyScheduleModel> onMarkDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final adherence = overview.adherence;
    final now = DateTime.now();
    final subjects = {for (final s in overview.subjects) s.id: s};
    final today = overview.schedules.where((s) => _occursOn(s, now)).toList()
      ..sort((a, b) => a.startMinuteOfDay.compareTo(b.startMinuteOfDay));
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.childProgressWeekTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _PercentRing(percent: adherence.percent),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      adherence.percent == null
                          ? l10n.childProgressNoData
                          : l10n.childProgressSummary(
                              adherence.completed,
                              adherence.expected,
                            ),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (adherence.days.isNotEmpty) ...[
                const SizedBox(height: 20),
                _WeekBars(days: adherence.days),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _LegendDot(
                      color: AppColors.primary,
                      label: l10n.childProgressDone,
                    ),
                    const SizedBox(width: 16),
                    _LegendDot(
                      color: AppColors.error.withValues(alpha: 0.35),
                      label: l10n.childProgressMissed,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          l10n.childTodayTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        if (today.isEmpty)
          Text(
            l10n.childTodayEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          )
        else
          for (final entry in today) ...[
            _EntryCard(
              entry: entry,
              subject: subjects[entry.subjectId],
              onTap: null,
              trailing: _DoneButton(
                done: overview.doneTodayIds.contains(entry.id),
                started: !_startToday(entry, now).isAfter(now),
                enabled: !isSaving,
                onPressed: () => onMarkDone(entry),
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }

  DateTime _startToday(StudyScheduleModel entry, DateTime now) => DateTime(
    now.year,
    now.month,
    now.day,
    entry.startAt.hour,
    entry.startAt.minute,
  );
}

class _DoneButton extends StatelessWidget {
  const _DoneButton({
    required this.done,
    required this.started,
    required this.enabled,
    required this.onPressed,
  });

  final bool done;
  final bool started;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (done) {
      return const Icon(
        Icons.check_circle_rounded,
        color: Color(0xFF22A06B),
        size: 30,
      );
    }
    return FilledButton.tonal(
      onPressed: !enabled
          ? null
          : started
          ? onPressed
          : () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.childMarkDoneNotYet),
                behavior: SnackBarBehavior.floating,
              ),
            ),
      style: FilledButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      child: Text(l10n.childMarkDone),
    );
  }
}

class _PercentRing extends StatelessWidget {
  const _PercentRing({required this.percent});

  final int? percent;

  @override
  Widget build(BuildContext context) {
    final value = percent;
    final color = value == null
        ? AppColors.textTertiaryLight
        : value >= 75
        ? const Color(0xFF22A06B)
        : value >= 40
        ? AppColors.coin
        : AppColors.error;
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: (value ?? 0) / 100,
            strokeWidth: 9,
            strokeCap: StrokeCap.round,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
          ),
          Center(
            child: Text(
              value == null ? '—' : '$value%',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.days});

  final List<AdherenceDayModel> days;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);
    final maxExpected = days.fold<int>(
      1,
      (m, d) => d.expected > m ? d.expected : m,
    );
    const barHeight = 72.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final day in days)
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: barHeight,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: day.expected == 0
                        ? Container(
                            width: 18,
                            height: 4,
                            decoration: BoxDecoration(
                              color: theme.brightness == Brightness.dark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          )
                        : Container(
                            width: 18,
                            height: barHeight * day.expected / maxExpected,
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: day.completed / day.expected,
                              widthFactor: 1,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  DateFormat.E(
                    locale,
                  ).format(DateTime.tryParse(day.date) ?? DateTime.now()),
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
