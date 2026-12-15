import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// One choice in an [AppSelectField].
class AppSelectOption<T> {
  const AppSelectOption({
    required this.value,
    required this.label,
    this.icon,
    this.color,
  });

  final T value;
  final String label;

  /// Optional leading icon for the option.
  final IconData? icon;

  /// Optional colour dot (e.g. a subject's colour). Ignored when [icon] is set.
  final Color? color;
}

/// The app's select control: a field that opens a bottom sheet of large,
/// rounded options with a check on the current one. Replaces Material's
/// dropdown popup, which looked out of place next to the app's cards.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
    this.sheetTitle,
    this.prefixIcon,
    this.validator,
    this.emptyTitle,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  final T? value;
  final List<AppSelectOption<T>> options;
  final ValueChanged<T?> onChanged;
  final String? hint;

  /// Title of the sheet; falls back to [hint].
  final String? sheetTitle;
  final IconData? prefixIcon;
  final FormFieldValidator<T>? validator;

  /// Shown in the sheet when [options] is empty (e.g. "No subjects yet").
  final String? emptyTitle;

  /// Optional button under [emptyTitle]; the sheet closes before it runs.
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  AppSelectOption<T>? _selected(T? v) {
    for (final o in options) {
      if (o.value == v) return o;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      key: ValueKey(value),
      initialValue: value,
      validator: validator,
      builder: (field) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final selected = _selected(field.value);
        final hasValue = selected != null;

        return Semantics(
          button: true,
          label: hint,
          value: selected?.label,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              FocusScope.of(context).unfocus();
              final picked = await _openSheet(context, field.value);
              if (picked == null) return;
              field.didChange(picked.value);
              onChanged(picked.value);
            },
            child: InputDecorator(
              isEmpty: !hasValue,
              isFocused: false,
              decoration: InputDecoration(
                hintText: hint,
                errorText: field.errorText,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                prefixIcon: _leading(selected, prefixIcon, isDark),
                suffixIcon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              child: hasValue
                  ? Text(
                      selected.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }

  Widget? _leading(AppSelectOption<T>? o, IconData? fallback, bool isDark) {
    final tint = isDark ? AppColors.primaryLight : AppColors.primary;
    if (o?.icon != null) return Icon(o!.icon, size: 20, color: tint);
    if (o?.color != null) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
        child: _Dot(color: o!.color!),
      );
    }
    if (fallback != null) return Icon(fallback, size: 20, color: tint);
    return null;
  }

  Future<AppSelectOption<T>?> _openSheet(BuildContext context, T? current) {
    return showModalBottomSheet<AppSelectOption<T>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.surfaceDark
          : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.7;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if ((sheetTitle ?? hint) != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Text(
                      sheetTitle ?? hint!,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                if (options.isEmpty && emptyTitle != null)
                  _EmptyOptions(
                    title: emptyTitle!,
                    actionLabel: emptyActionLabel,
                    onAction: onEmptyAction == null
                        ? null
                        : () {
                            Navigator.of(sheetContext).pop();
                            onEmptyAction!();
                          },
                  ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: options.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final o = options[i];
                      final isSelected = o.value == current;
                      final accent = isDark
                          ? AppColors.primaryLight
                          : AppColors.primary;
                      return Material(
                        color: isSelected
                            ? accent.withValues(alpha: isDark ? 0.16 : 0.08)
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected
                                ? accent
                                : (isDark
                                      ? AppColors.borderDark
                                      : AppColors.borderLight),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.of(sheetContext).pop(o),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                if (o.icon != null) ...[
                                  Icon(o.icon, size: 22, color: accent),
                                  const SizedBox(width: 12),
                                ] else if (o.color != null) ...[
                                  _Dot(color: o.color!),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Text(
                                    o.label,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                                AnimatedOpacity(
                                  opacity: isSelected ? 1 : 0,
                                  duration: const Duration(milliseconds: 150),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: accent,
                                    size: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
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

class _EmptyOptions extends StatelessWidget {
  const _EmptyOptions({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 44,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiaryLight,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_rounded),
                label: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6),
        ],
      ),
    );
  }
}

/// Parses a "#RRGGBB" subject colour; null when missing or malformed.
Color? parseHexColor(String? hex) {
  if (hex == null) return null;
  final h = hex.replaceFirst('#', '');
  if (h.length != 6) return null;
  final v = int.tryParse(h, radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}
