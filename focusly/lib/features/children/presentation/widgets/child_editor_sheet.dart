import 'package:flutter/material.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/subject_style.dart';
import '../../../subjects/presentation/widgets/subject_style_pickers.dart';
import '../../data/child_models.dart';

/// What the child editor returns.
class ChildDraft {
  final String name;
  final String grade;
  final String color;

  const ChildDraft({
    required this.name,
    required this.grade,
    required this.color,
  });
}

/// Opens the add/edit child sheet. Returns null when dismissed.
Future<ChildDraft?> showChildEditorSheet(
  BuildContext context, {
  ChildModel? child,
}) {
  return showModalBottomSheet<ChildDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ChildEditorSheet(child: child),
  );
}

class _ChildEditorSheet extends StatefulWidget {
  const _ChildEditorSheet({this.child});

  final ChildModel? child;

  @override
  State<_ChildEditorSheet> createState() => _ChildEditorSheetState();
}

class _ChildEditorSheetState extends State<_ChildEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _grade;
  late String _color;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.child?.name ?? '');
    _grade = TextEditingController(text: widget.child?.grade ?? '');
    _color = widget.child?.color ?? SubjectPalette.defaultOption.hex;
  }

  @override
  void dispose() {
    _name.dispose();
    _grade.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ChildDraft(
        name: _name.text.trim(),
        grade: _grade.text.trim(),
        color: _color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EditorSheetFrame(
      title: widget.child == null
          ? l10n.childrenEditorAddTitle
          : l10n.childrenEditorEditTitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            EditorLabel(l10n.childrenNameLabel),
            TextFormField(
              controller: _name,
              autofocus: widget.child == null,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: l10n.childrenNameHint,
                counterText: '',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.childrenNameRequired
                  : null,
            ),
            const SizedBox(height: 18),
            EditorLabel(l10n.childrenGradeLabel),
            TextFormField(
              controller: _grade,
              maxLength: 40,
              decoration: InputDecoration(
                hintText: l10n.childrenGradeHint,
                counterText: '',
              ),
            ),
            const SizedBox(height: 18),
            EditorLabel(l10n.childrenColorLabel),
            SubjectColorPicker(
              selectedHex: _color,
              onSelected: (hex) => setState(() => _color = hex),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(
                  widget.child == null ? l10n.childrenAdd : l10n.commonSave,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the "add subject" sheet for a child. Returns (name, color hex).
Future<(String, String)?> showChildSubjectSheet(BuildContext context) {
  return showModalBottomSheet<(String, String)>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _ChildSubjectSheet(),
  );
}

class _ChildSubjectSheet extends StatefulWidget {
  const _ChildSubjectSheet();

  @override
  State<_ChildSubjectSheet> createState() => _ChildSubjectSheetState();
}

class _ChildSubjectSheetState extends State<_ChildSubjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  String _color = SubjectPalette.defaultOption.hex;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EditorSheetFrame(
      title: l10n.childAddSubject,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            EditorLabel(l10n.childSubjectNameLabel),
            TextFormField(
              controller: _name,
              autofocus: true,
              maxLength: 80,
              decoration: InputDecoration(
                hintText: l10n.childSubjectNameHint,
                counterText: '',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.schedulesFieldRequired
                  : null,
            ),
            const SizedBox(height: 18),
            EditorLabel(l10n.childrenColorLabel),
            SubjectColorPicker(
              selectedHex: _color,
              onSelected: (hex) => setState(() => _color = hex),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  Navigator.of(context).pop((_name.text.trim(), _color));
                },
                child: Text(l10n.childAddSubject),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded sheet with a grab handle, a title and a close button.
class EditorSheetFrame extends StatelessWidget {
  const EditorSheetFrame({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class EditorLabel extends StatelessWidget {
  const EditorLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Round avatar with the child's color and initial.
class ChildAvatar extends StatelessWidget {
  const ChildAvatar({super.key, required this.child, this.size = 48});

  final ChildModel child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = SubjectPalette.resolveColor(child.color);
    final onColor = color.computeLuminance() > 0.55
        ? AppColors.textPrimaryLight
        : Colors.white;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        child.initial,
        style: TextStyle(
          color: onColor,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.42,
        ),
      ),
    );
  }
}
