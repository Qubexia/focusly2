import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/child_models.dart';
import '../cubit/children_cubit.dart';
import '../widgets/child_editor_sheet.dart';

/// "Follow your children": the parent's list of child profiles.
class ChildrenPage extends StatelessWidget {
  const ChildrenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChildrenCubit()..load(),
      child: const _ChildrenView(),
    );
  }
}

class _ChildrenView extends StatelessWidget {
  const _ChildrenView();

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<ChildrenCubit>();
    final draft = await showChildEditorSheet(context);
    if (draft == null || !context.mounted) return;
    final child = await cubit.create(
      name: draft.name,
      grade: draft.grade,
      color: draft.color,
    );
    if (child != null && context.mounted) {
      await _open(context, child);
    }
  }

  Future<void> _open(BuildContext context, ChildModel child) async {
    final cubit = context.read<ChildrenCubit>();
    await context.push('/children/${child.id}');
    // Names, colors or the list itself may have changed on the child page.
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<ChildrenCubit, ChildrenState>(
      listenWhen: (a, b) => b.feedback != null && a.feedback != b.feedback,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.feedback!),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.read<ChildrenCubit>().clearFeedback();
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.childrenTitle)),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: state.isSaving ? null : () => _add(context),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: Text(l10n.childrenAdd),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: _Hero(count: state.children.length, isDark: isDark),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<ChildrenCubit>().load(),
                  child: _body(context, state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, ChildrenState state) {
    final l10n = AppLocalizations.of(context);
    if (state.isLoading && state.children.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null && state.children.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          ChildrenEmptyState(
            icon: Icons.cloud_off_rounded,
            title: l10n.childrenLoadErrorTitle,
            description: state.errorMessage!,
            actionLabel: l10n.commonRetry,
            onPressed: () => context.read<ChildrenCubit>().load(),
          ),
        ],
      );
    }
    if (state.children.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          ChildrenEmptyState(
            icon: Icons.family_restroom_rounded,
            title: l10n.childrenEmptyTitle,
            description: l10n.childrenEmptyDescription,
            actionLabel: l10n.childrenAdd,
            onPressed: () => _add(context),
          ),
        ],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: state.children.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final child = state.children[index];
        return _ChildCard(child: child, onTap: () => _open(context, child));
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.count, required this.isDark});

  final int count;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.darkGradient : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.childrenHeroTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.childrenHeroSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              l10n.childrenCount(count),
              style: theme.textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child, required this.onTap});

  final ChildModel child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.cardDark : AppColors.cardLight,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              ChildAvatar(child: child, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (child.grade != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        child.grade!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class ChildrenEmptyState extends StatelessWidget {
  const ChildrenEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 40, color: AppColors.primary),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        if (actionLabel != null && onPressed != null) ...[
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.add_rounded),
            label: Text(actionLabel!),
          ),
        ],
      ],
    );
  }
}
