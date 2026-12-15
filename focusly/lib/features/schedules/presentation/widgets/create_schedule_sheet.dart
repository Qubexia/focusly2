import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:zakerly/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../subjects/data/models/subject_model.dart';
import '../../../subjects/data/repositories/subjects_repository.dart';
import '../../data/models/schedule_model.dart';

/// Everything entered in the sheet, for callers using [CreateScheduleSheet.onSubmit].
class ScheduleSheetValues {
  final String subjectId;
  final String title;
  final DateTime startAt;
  final DateTime endAt;

  /// Dart weekdays (Mon=1..Sun=7).
  final List<int> daysOfWeek;
  final int reminderMinutesBefore;
  final bool reminderEnabled;

  /// 'study' or 'lesson'.
  final String entryType;
  final String? location;
  final String? teacherName;

  const ScheduleSheetValues({
    required this.subjectId,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.daysOfWeek,
    required this.reminderMinutesBefore,
    required this.reminderEnabled,
    required this.entryType,
    this.location,
    this.teacherName,
  });
}

class CreateScheduleSheet extends StatefulWidget {
  const CreateScheduleSheet({
    super.key,
    required this.selectedDate,
    this.onSave,
    this.onSubmit,
    this.isSaving = false,
    this.initialSchedule,
    this.lockedSubjectId,
    this.subjects,
    this.weeklyTimetable = false,
  }) : assert(onSave != null || onSubmit != null);

  final DateTime selectedDate;
  final bool isSaving;

  /// The subjects to choose from. When null they are loaded from the API.
  final List<SubjectModel>? subjects;

  /// Timetable mode (a child's week): asks for study vs lesson with place and
  /// teacher, hides the date (a new entry starts at its next session) and
  /// makes the title optional (it defaults to the subject name).
  final bool weeklyTimetable;

  /// Receives every field. Used instead of [onSave] when given.
  final void Function(ScheduleSheetValues values)? onSubmit;

  /// When set, the sheet is scoped to this subject and hides the subject picker.
  final String? lockedSubjectId;

  /// When provided, the sheet opens in edit mode and pre-fills its fields from
  /// this schedule. The [onSave] callback should then perform an update.
  final StudyScheduleModel? initialSchedule;

  final Function({
    required String subjectId,
    required String title,
    required DateTime startAt,
    DateTime? endAt,
    required List<int> daysOfWeek,
    required int reminderMinutesBefore,
    required bool reminderEnabled,
  })?
  onSave;

  @override
  State<CreateScheduleSheet> createState() => _CreateScheduleSheetState();
}

/// Space between a section label and its field, and between sections.
const double _labelGap = 8;
const double _sectionGap = 18;

class _CreateScheduleSheetState extends State<CreateScheduleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();

  String? _selectedSubjectId;
  late DateTime _selectedDate;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  List<int> _selectedDays = [1, 2, 3, 4, 5]; // Mon-Fri by default
  bool _reminderEnabled = true;
  int _reminderOffset = 15;
  String _entryType = 'study';
  final _locationController = TextEditingController();
  final _teacherController = TextEditingController();

  List<SubjectModel> _subjects = [];
  bool _isLoadingSubjects = true;

  bool get _isEdit => widget.initialSchedule != null;

  static const _allowedReminderOffsets = {0, 5, 15, 30};

  @override
  void initState() {
    super.initState();
    _selectedDate = _dateOnly(widget.selectedDate);
    _selectedSubjectId = widget.lockedSubjectId;
    _prefillFromInitial();
    final given = widget.subjects;
    if (given != null) {
      _subjects = given;
      _isLoadingSubjects = false;
      if (!given.any((s) => s.id == _selectedSubjectId) && given.isNotEmpty) {
        _selectedSubjectId = given.first.id;
      }
    } else if (widget.lockedSubjectId == null) {
      _loadSubjects();
    } else {
      _isLoadingSubjects = false;
    }
  }

  void _prefillFromInitial() {
    final initial = widget.initialSchedule;
    if (initial == null) return;
    _titleController.text = initial.title;
    _selectedSubjectId = initial.subjectId.isEmpty ? null : initial.subjectId;
    _selectedDate = _dateOnly(initial.startAt);
    _startTime = TimeOfDay(
      hour: initial.startAt.hour,
      minute: initial.startAt.minute,
    );
    final end = initial.endAt;
    if (end != null) {
      _endTime = TimeOfDay(hour: end.hour, minute: end.minute);
    }
    if (initial.daysOfWeek.isNotEmpty) {
      // Stored days use API weekdays (Sun=0..Sat=6); the picker uses Dart
      // weekdays (Mon=1..Sun=7).
      _selectedDays =
          initial.daysOfWeek.map((d) => d == 0 ? 7 : d).toSet().toList()
            ..sort();
    }
    _reminderEnabled = initial.reminderEnabled;
    _entryType = initial.entryType;
    _locationController.text = initial.location ?? '';
    _teacherController.text = initial.teacherName ?? '';
    _reminderOffset =
        _allowedReminderOffsets.contains(initial.reminderMinutesBefore)
        ? initial.reminderMinutesBefore
        : 15;
  }

  Future<void> _loadSubjects() async {
    try {
      final repo = SubjectsRepository();
      final subjects = await repo.getSubjects(kind: 'all');
      if (mounted) {
        setState(() {
          _subjects = subjects;
          _isLoadingSubjects = false;
          final hasSelection = subjects.any((s) => s.id == _selectedSubjectId);
          if (!hasSelection && subjects.isNotEmpty) {
            _selectedSubjectId = subjects.first.id;
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingSubjects = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _teacherController.dispose();
    super.dispose();
  }

  void _toggleDay(int day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        if (_selectedDays.length > 1) {
          _selectedDays.remove(day);
        }
      } else {
        _selectedDays.add(day);
      }
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  bool _isPastStartTime(TimeOfDay time) {
    // In timetable mode the date follows the chosen days, so any time works.
    if (widget.weeklyTimetable) return false;
    final now = DateTime.now();
    if (!_isSameDay(_selectedDate, now)) {
      return false;
    }

    final selectedDateTime = _combineDateAndTime(_selectedDate, time);
    return selectedDateTime.isBefore(now);
  }

  void _showValidationMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final l10n = AppLocalizations.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.black12,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEdit
                            ? l10n.schedulesEditBlockTitle
                            : l10n.schedulesCreateBlockTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white10
                              : Colors.black.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (widget.lockedSubjectId == null) ...[
                  _SectionLabel(label: l10n.schedulesSubjectLabel),
                  const SizedBox(height: _labelGap),
                  _isLoadingSubjects
                      ? const Center(child: LinearProgressIndicator())
                      : AppSelectField<String>(
                          value: _selectedSubjectId,
                          hint: l10n.schedulesSelectSubjectHint,
                          sheetTitle: l10n.schedulesSubjectLabel,
                          emptyTitle: l10n.subjectsEmptyTitle,
                          emptyActionLabel: l10n.subjectsCreateSubject,
                          onEmptyAction: () {
                            // Leave this sheet; subjects are created on their page.
                            final router = GoRouter.of(context);
                            Navigator.pop(context);
                            router.push('/subjects');
                          },
                          options: _subjects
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
                          onChanged: (val) =>
                              setState(() => _selectedSubjectId = val),
                          validator: (val) =>
                              val == null ? l10n.schedulesFieldRequired : null,
                        ),
                  const SizedBox(height: _sectionGap),
                ],
                if (widget.weeklyTimetable) ...[
                  _SectionLabel(label: l10n.childEntryTypeLabel),
                  const SizedBox(height: _labelGap),
                  _EntryTypeToggle(
                    value: _entryType,
                    onChanged: (type) => setState(() => _entryType = type),
                  ),
                  const SizedBox(height: _sectionGap),
                ],
                _SectionLabel(label: l10n.schedulesBlockTitleLabel),
                const SizedBox(height: _labelGap),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: widget.weeklyTimetable
                        ? _selectedSubjectName ?? l10n.schedulesBlockTitleHint
                        : l10n.schedulesBlockTitleHint,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  validator: (val) =>
                      !widget.weeklyTimetable && (val == null || val.isEmpty)
                      ? l10n.schedulesFieldRequired
                      : null,
                ),
                const SizedBox(height: _sectionGap),
                if (widget.weeklyTimetable && _entryType == 'lesson') ...[
                  _SectionLabel(label: l10n.childEntryLocationLabel),
                  const SizedBox(height: _labelGap),
                  TextFormField(
                    controller: _locationController,
                    maxLength: 120,
                    decoration: InputDecoration(
                      hintText: l10n.childEntryLocationHint,
                      counterText: '',
                      prefixIcon: const Icon(Icons.place_outlined),
                    ),
                  ),
                  const SizedBox(height: _sectionGap),
                  _SectionLabel(label: l10n.childEntryTeacherLabel),
                  const SizedBox(height: _labelGap),
                  TextFormField(
                    controller: _teacherController,
                    maxLength: 80,
                    decoration: InputDecoration(
                      hintText: l10n.childEntryTeacherHint,
                      counterText: '',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: _sectionGap),
                ],
                if (!widget.weeklyTimetable) ...[
                  _SectionLabel(label: l10n.schedulesSelectedDayLabel),
                  const SizedBox(height: _labelGap),
                  _PickerButton(
                    icon: Icons.event_rounded,
                    label: _formatDate(context, _selectedDate),
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: _sectionGap),
                ],
                _SectionLabel(label: l10n.schedulesTimeRangeLabel),
                const SizedBox(height: _labelGap),
                Row(
                  children: [
                    Expanded(
                      child: _PickerButton(
                        label: l10n.schedulesStartsAt(
                          _startTime.format(context),
                        ),
                        icon: Icons.login_rounded,
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: _startTime,
                          );
                          if (time == null) return;
                          if (_isPastStartTime(time)) {
                            _showValidationMessage(
                              l10n.schedulesStartTimePastError,
                            );
                            return;
                          }

                          setState(() {
                            _startTime = time;
                            if (!_combineDateAndTime(
                              _selectedDate,
                              _endTime,
                            ).isAfter(
                              _combineDateAndTime(_selectedDate, _startTime),
                            )) {
                              _endTime = TimeOfDay(
                                hour: (time.hour + 1) % 24,
                                minute: time.minute,
                              );
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PickerButton(
                        label: l10n.schedulesEndsAt(_endTime.format(context)),
                        icon: Icons.logout_rounded,
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: _endTime,
                          );
                          if (time == null) return;
                          final selectedEnd = _combineDateAndTime(
                            _selectedDate,
                            time,
                          );
                          final selectedStart = _combineDateAndTime(
                            _selectedDate,
                            _startTime,
                          );

                          if (!selectedEnd.isAfter(selectedStart)) {
                            _showValidationMessage(
                              l10n.schedulesEndAfterStartError,
                            );
                            return;
                          }

                          setState(() => _endTime = time);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: _sectionGap),
                _SectionLabel(label: l10n.schedulesDaysOfWeekLabel),
                const SizedBox(height: _labelGap),
                _DaysPicker(selectedDays: _selectedDays, onToggle: _toggleDay),
                const SizedBox(height: _sectionGap),
                _ReminderToggle(
                  label: l10n.schedulesRemindersLabel,
                  value: _reminderEnabled,
                  onChanged: (val) => setState(() => _reminderEnabled = val),
                ),
                if (_reminderEnabled) ...[
                  const SizedBox(height: 10),
                  AppSelectField<int>(
                    value: _reminderOffset,
                    sheetTitle: l10n.schedulesRemindersLabel,
                    prefixIcon: Icons.notifications_active_rounded,
                    options: [
                      AppSelectOption(
                        value: 0,
                        label: l10n.schedulesReminderAtStart,
                      ),
                      AppSelectOption(
                        value: 5,
                        label: l10n.schedulesReminderMinutesBefore(5),
                      ),
                      AppSelectOption(
                        value: 15,
                        label: l10n.schedulesReminderMinutesBefore(15),
                      ),
                      AppSelectOption(
                        value: 30,
                        label: l10n.schedulesReminderMinutesBefore(30),
                      ),
                    ],
                    onChanged: (val) =>
                        setState(() => _reminderOffset = val ?? 15),
                  ),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: widget.isSaving ? null : _submit,
                    child: widget.isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEdit
                                ? l10n.commonSave
                                : l10n.schedulesCreateButton,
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

  Future<void> _pickDate() async {
    final today = _dateOnly(DateTime.now());
    final initial = _selectedDate.isBefore(today) ? today : _selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked == null) return;
    setState(() => _selectedDate = _dateOnly(picked));
  }

  String? get _selectedSubjectName {
    for (final s in _subjects) {
      if (s.id == _selectedSubjectId) return s.name;
    }
    return null;
  }

  /// Timetable mode: a new entry starts at its first upcoming session; an
  /// edited one keeps its first day so its history stays.
  DateTime _timetableStart() {
    final initial = widget.initialSchedule;
    if (initial != null) {
      return _combineDateAndTime(_dateOnly(initial.startAt), _startTime);
    }
    final now = DateTime.now();
    final today = _dateOnly(now);
    for (var i = 0; i < 8; i++) {
      final day = DateTime(today.year, today.month, today.day + i);
      if (!_selectedDays.contains(day.weekday)) continue;
      final start = _combineDateAndTime(day, _startTime);
      if (start.isAfter(now)) return start;
    }
    return _combineDateAndTime(today, _startTime);
  }

  void _submitTimetable() {
    final l10n = AppLocalizations.of(context);
    final start = _timetableStart();
    var end = _combineDateAndTime(_dateOnly(start), _endTime);
    if (!end.isAfter(start)) {
      _showValidationMessage(l10n.schedulesEndAfterStartError);
      return;
    }
    final typed = _titleController.text.trim();
    final isLesson = _entryType == 'lesson';
    widget.onSubmit?.call(
      ScheduleSheetValues(
        subjectId: _selectedSubjectId!,
        title: typed.isNotEmpty ? typed : (_selectedSubjectName ?? ''),
        startAt: start,
        endAt: end,
        daysOfWeek: _selectedDays,
        reminderMinutesBefore: _reminderOffset,
        reminderEnabled: _reminderEnabled,
        entryType: _entryType,
        location: isLesson ? _locationController.text.trim() : null,
        teacherName: isLesson ? _teacherController.text.trim() : null,
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _selectedSubjectId == null) {
      return;
    }
    if (widget.weeklyTimetable) {
      _submitTimetable();
      return;
    }

    final l10n = AppLocalizations.of(context);
    final today = _dateOnly(DateTime.now());
    final selectedDay = _dateOnly(_selectedDate);

    if (selectedDay.isBefore(today)) {
      _showValidationMessage(l10n.schedulesPastDayError);
      return;
    }

    final start = _combineDateAndTime(selectedDay, _startTime);
    final end = _combineDateAndTime(selectedDay, _endTime);

    if (_isSameDay(selectedDay, today) && start.isBefore(DateTime.now())) {
      _showValidationMessage(l10n.schedulesStartTimePastError);
      return;
    }

    if (!end.isAfter(start)) {
      _showValidationMessage(l10n.schedulesEndAfterStartError);
      return;
    }

    final onSubmit = widget.onSubmit;
    if (onSubmit != null) {
      onSubmit(
        ScheduleSheetValues(
          subjectId: _selectedSubjectId!,
          title: _titleController.text.trim(),
          startAt: start,
          endAt: end,
          daysOfWeek: _selectedDays,
          reminderMinutesBefore: _reminderOffset,
          reminderEnabled: _reminderEnabled,
          entryType: _entryType,
        ),
      );
      return;
    }
    widget.onSave?.call(
      subjectId: _selectedSubjectId!,
      title: _titleController.text.trim(),
      startAt: start,
      endAt: end,
      daysOfWeek: _selectedDays,
      reminderEnabled: _reminderEnabled,
      reminderMinutesBefore: _reminderOffset,
    );
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _formatDate(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).format(date);
  }
}

class _EntryTypeToggle extends StatelessWidget {
  const _EntryTypeToggle({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      segments: [
        ButtonSegment(
          value: 'study',
          icon: const Icon(Icons.menu_book_rounded),
          label: Text(l10n.childEntryStudy),
        ),
        ButtonSegment(
          value: 'lesson',
          icon: const Icon(Icons.co_present_rounded),
          label: Text(l10n.childEntryLesson),
        ),
      ],
      selected: {value},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

class _DaysPicker extends StatelessWidget {
  const _DaysPicker({required this.selectedDays, required this.onToggle});
  final List<int> selectedDays;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final narrowWeekday = DateFormat('EEEEE', locale);
    // 2024-01-01 is a Monday; offsetting by index yields Mon..Sun (day 1..7).
    final labels = List.generate(
      7,
      (index) => narrowWeekday.format(DateTime(2024, 1, 1 + index)),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: List.generate(7, (index) {
        final day = index + 1;
        final isSelected = selectedDays.contains(day);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () => onToggle(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 42,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.surfaceDark : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : (isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight),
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
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Reminder on/off as a field-height row, so it lines up with the inputs.
class _ReminderToggle extends StatelessWidget {
  const _ReminderToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                Icon(
                  value
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_off_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: value,
                  activeThumbColor: AppColors.primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: onChanged,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.textSecondaryDark
            : AppColors.textSecondaryLight,
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  const _PickerButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
