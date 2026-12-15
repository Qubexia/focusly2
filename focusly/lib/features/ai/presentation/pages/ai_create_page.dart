import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../coins/data/models/coin_models.dart';
import '../../../coins/presentation/cubit/coins_cubit.dart';
import '../../../coins/presentation/widgets/coin_widgets.dart';
import '../../data/models/ai_models.dart';
import '../cubit/ai_create_cubit.dart';
import '../widgets/ai_type_style.dart';
import 'ai_result_navigation.dart';

/// Pick material for one AI action, pay, and wait for the result.
class AiCreatePage extends StatelessWidget {
  const AiCreatePage({
    super.key,
    required this.type,
    this.subjectId,
    this.sourceJobId,
  });

  final AiJobType type;
  final String? subjectId;

  /// Set for "quiz me on this file": the job's files are reused.
  final String? sourceJobId;

  @override
  Widget build(BuildContext context) {
    final coins = context.read<CoinsCubit>();
    return BlocProvider(
      create: (_) => AiCreateCubit(
        type: type,
        subjectId: subjectId,
        sourceJobId: sourceJobId,
        onWalletChanged: coins.refreshWallet,
      )
        ..loadSubjects()
        ..loadSourceJob(),
      child: const _AiCreateView(),
    );
  }
}

class _AiCreateView extends StatefulWidget {
  const _AiCreateView();

  @override
  State<_AiCreateView> createState() => _AiCreateViewState();
}

class _AiCreateViewState extends State<_AiCreateView> {
  final TextEditingController _prompt = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  static const _mb = 1024 * 1024;

  @override
  void initState() {
    super.initState();
    _prompt.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  AiCreateCubit get _cubit => context.read<AiCreateCubit>();

  int get _remaining => AiCreateCubit.maxSources - _cubit.state.sources.length;

  void _toast(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Turns picked paths into sources, refusing unknown types and huge files.
  Future<void> _addPaths(List<String> paths, {AiSourceKind? forceKind}) async {
    final l10n = AppLocalizations.of(context);
    final picked = <AiSourceFile>[];
    for (final path in paths) {
      final name = path.split(RegExp(r'[\\/]+')).last;
      final kind = forceKind ?? AiSourceFile.kindForName(name);
      if (kind == null) {
        _toast(l10n.aiErrorUnsupportedFile, error: true);
        continue;
      }
      final size = await File(path).length();
      final limit = switch (kind) {
        AiSourceKind.audio => 20 * _mb,
        AiSourceKind.image => 12 * _mb,
        AiSourceKind.pdf => 25 * _mb,
      };
      if (size > limit) {
        _toast(l10n.aiErrorFileTooLarge, error: true);
        continue;
      }
      picked.add(
        AiSourceFile(path: path, name: name, kind: kind, sizeBytes: size),
      );
    }
    if (picked.isNotEmpty) _cubit.addSources(picked);
  }

  Future<void> _pickCamera() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 2400,
      maxHeight: 2400,
    );
    if (image != null) {
      await _addPaths([image.path], forceKind: AiSourceKind.image);
    }
  }

  Future<void> _pickGallery() async {
    final images = await _imagePicker.pickMultiImage(
      imageQuality: 85,
      maxWidth: 2400,
      maxHeight: 2400,
      limit: _remaining > 1 ? _remaining : null,
    );
    if (images.isNotEmpty) {
      await _addPaths(
        images.take(_remaining).map((i) => i.path).toList(),
        forceKind: AiSourceKind.image,
      );
    }
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      allowMultiple: true,
    );
    final paths =
        result?.files.map((f) => f.path).whereType<String>().toList() ?? [];
    if (paths.isNotEmpty) await _addPaths(paths.take(_remaining).toList());
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    final path = result?.files.single.path;
    if (path != null) await _addPaths([path]);
  }

  int _cost(CoinWallet? wallet, AiCreateState state) {
    if (wallet == null) return 0;
    return wallet.costOf(state.type.key) +
        (state.hasAudio ? wallet.costOf(AiFeature.audioSurcharge) : 0);
  }

  bool _canSubmit(AiCreateState state) {
    if (state.subjectId == null || state.isBusy) return false;
    if (state.sources.isNotEmpty || state.sourceJobId != null) return true;
    return state.type.allowsTextOnly && _prompt.text.trim().isNotEmpty;
  }

  Future<void> _submit(AiCreateState state) async {
    FocusScope.of(context).unfocus();
    final coins = context.read<CoinsCubit>();
    final wallet = coins.state.wallet ?? await coins.refreshWallet();
    if (!mounted) return;
    final cost = _cost(wallet, state);
    if (wallet != null && wallet.balance < cost) {
      await showInsufficientCoinsSheet(
        context,
        InsufficientCoins(required: cost, balance: wallet.balance),
      );
      return;
    }
    await _cubit.submit(_prompt.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AiCreateCubit, AiCreateState>(
      listenWhen: (a, b) =>
          a.errorMessage != b.errorMessage ||
          a.insufficientCoins != b.insufficientCoins ||
          a.phase != b.phase,
      listener: (context, state) async {
        if (state.phase == AiCreatePhase.done && state.result.isNotEmpty) {
          final subject = state.subjects
              .where((s) => s.id == state.subjectId)
              .firstOrNull;
          await openAiResult(
            context,
            state.result,
            replace: true,
            subjectName: subject?.name,
          );
          return;
        }
        if (state.insufficientCoins != null) {
          final info = state.insufficientCoins!;
          _cubit.clearMessages();
          await showInsufficientCoinsSheet(context, info);
          return;
        }
        if (state.phase == AiCreatePhase.editing &&
            state.errorMessage != null) {
          _toast(state.errorMessage!, error: true);
          _cubit.clearMessages();
        }
      },
      builder: (context, state) {
        final style = AiTypeStyle.of(state.type);
        return PopScope(
          canPop: !state.isBusy,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && state.isBusy) _toast(l10n.aiCreateLeaveHint);
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(state.type.title(l10n)),
              actions: const [
                Padding(
                  padding: EdgeInsetsDirectional.only(end: 12),
                  child: Center(child: CoinBalanceChip()),
                ),
              ],
            ),
            body: switch (state.phase) {
              AiCreatePhase.uploading ||
              AiCreatePhase.generating => _WorkingView(state: state),
              AiCreatePhase.failed => _FailedView(
                message: state.errorMessage ?? l10n.aiErrorJobFailed,
                onRetry: _cubit.backToEditing,
              ),
              _ =>
                state.isLoadingSubjects
                    ? const Center(child: CircularProgressIndicator())
                    : state.subjects.isEmpty
                    ? _NoSubjects(
                        onAdd: () async {
                          await context.push('/subjects');
                          if (mounted) await _cubit.loadSubjects();
                        },
                      )
                    : _buildForm(context, state, style),
            },
            bottomNavigationBar:
                state.phase == AiCreatePhase.editing &&
                    !state.isLoadingSubjects &&
                    state.subjects.isNotEmpty
                ? _buildBottomBar(context, state, style)
                : null,
          ),
        );
      },
    );
  }

  Widget _buildForm(
    BuildContext context,
    AiCreateState state,
    AiTypeStyle style,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final type = state.type;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _TypeHeader(type: type, style: style),
        const SizedBox(height: 20),
        _SectionLabel(l10n.aiCreateSubject),
        AppSelectField<String>(
          value: state.subjectId,
          hint: l10n.aiSubjectLabel,
          sheetTitle: l10n.aiSubjectLabel,
          options: state.subjects
              .map(
                (s) => AppSelectOption<String>(
                  value: s.id,
                  label: s.name,
                  color: parseHexColor(s.color) ?? AppColors.primary,
                ),
              )
              .toList(),
          onChanged: (id) {
            if (id != null) _cubit.selectSubject(id);
          },
        ),
        const SizedBox(height: 20),
        _SectionLabel(l10n.aiCreateMaterial),
        if (state.sourceJobId != null)
          _InfoCard(
            icon: Icons.link_rounded,
            color: style.color,
            text: l10n.aiReuseSource,
          )
        else ...[
          Row(
            children: [
              _SourceButton(
                icon: Icons.photo_camera_outlined,
                label: l10n.aiSourceCamera,
                color: style.color,
                onTap: _remaining > 0 ? _pickCamera : null,
              ),
              const SizedBox(width: 8),
              _SourceButton(
                icon: Icons.photo_library_outlined,
                label: l10n.aiSourceGallery,
                color: style.color,
                onTap: _remaining > 0 ? _pickGallery : null,
              ),
              const SizedBox(width: 8),
              _SourceButton(
                icon: Icons.picture_as_pdf_outlined,
                label: l10n.aiSourcePdf,
                color: style.color,
                onTap: _remaining > 0 ? _pickPdf : null,
              ),
              const SizedBox(width: 8),
              _SourceButton(
                icon: Icons.graphic_eq_rounded,
                label: l10n.aiSourceAudio,
                color: style.color,
                onTap: _remaining > 0 ? _pickAudio : null,
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final (index, source) in state.sources.indexed)
            _SourceTile(
              source: source,
              // Picked photos arrive with temporary names such as
              // "scaled_44.png", so they are numbered instead.
              label: source.kind == AiSourceKind.image
                  ? l10n.aiSourcePhotoLabel(
                      state.sources
                          .take(index + 1)
                          .where((s) => s.kind == AiSourceKind.image)
                          .length,
                    )
                  : source.name,
              onRemove: () => _cubit.removeSource(source),
            ),
          Text(
            l10n.aiSourcesHint,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
          ),
        ],
        const SizedBox(height: 20),
        _SectionLabel(
          type == AiJobType.explain
              ? l10n.aiQuestionLabelExplain
              : type == AiJobType.solve
              ? l10n.aiQuestionLabelSolve
              : l10n.aiFocusLabel,
        ),
        TextField(
          controller: _prompt,
          minLines: type.allowsTextOnly ? 3 : 1,
          maxLines: 6,
          maxLength: 1000,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            hintText: type == AiJobType.explain
                ? l10n.aiQuestionHintExplain
                : type == AiJobType.solve
                ? l10n.aiQuestionHintSolve
                : l10n.aiFocusHint,
            helperText: type.allowsTextOnly
                ? l10n.aiQuestionOptionalWithFile
                : null,
            helperMaxLines: 2,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _SectionLabel(l10n.aiOptionLanguage),
        _ChoiceRow<String>(
          value: state.language,
          color: style.color,
          options: {
            'auto': l10n.aiLangAuto,
            'ar': l10n.aiLangArabic,
            'en': l10n.aiLangEnglish,
            'fr': l10n.aiLangFrench,
          },
          onSelected: _cubit.setLanguage,
        ),
        if (type == AiJobType.studyPack) ...[
          const SizedBox(height: 16),
          _SectionLabel(l10n.aiOptionDetail),
          _ChoiceRow<String>(
            value: state.detailLevel,
            color: style.color,
            options: {
              'short': l10n.subjectsLengthShort,
              'medium': l10n.subjectsLengthMedium,
              'long': l10n.subjectsLengthDetailed,
            },
            onSelected: _cubit.setDetailLevel,
          ),
        ],
        if (type.hasQuestionCount) ...[
          const SizedBox(height: 16),
          _SectionLabel(l10n.aiOptionCount),
          _ChoiceRow<int>(
            value: state.questionCount,
            color: style.color,
            options: const {5: '5', 10: '10', 15: '15', 20: '20'},
            onSelected: _cubit.setQuestionCount,
          ),
        ],
      ],
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    AiCreateState state,
    AiTypeStyle style,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return BlocBuilder<CoinsCubit, CoinsState>(
      builder: (context, coins) {
        final wallet = coins.wallet;
        final cost = _cost(wallet, state);
        final enough = wallet == null || wallet.balance >= cost;
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: theme.dividerColor.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (wallet != null)
                  Row(
                    children: [
                      const CoinIcon(size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          cost == 0
                              ? l10n.coinsFeatureFree
                              : l10n.coinsCostNote(cost, wallet.balance),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: enough ? null : AppColors.error,
                          ),
                        ),
                      ),
                      if (state.hasAudio &&
                          wallet.costOf(AiFeature.audioSurcharge) > 0)
                        Text(
                          l10n.aiAudioSurchargeNote(
                            wallet.costOf(AiFeature.audioSurcharge),
                          ),
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _canSubmit(state) ? () => _submit(state) : null,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(l10n.aiGenerateNow),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    backgroundColor: style.color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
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

class _TypeHeader extends StatelessWidget {
  const _TypeHeader({required this.type, required this.style});

  final AiJobType type;
  final AiTypeStyle style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: style.gradient),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: style.color.withValues(alpha: 0.25),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(style.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.title(l10n),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  type.subtitle(l10n),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Expanded(
      child: Material(
        color: color.withValues(alpha: enabled ? 0.1 : 0.04),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icon, color: enabled ? color : Colors.grey),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: enabled ? color : Colors.grey,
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

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.source,
    required this.label,
    required this.onRemove,
  });

  final AiSourceFile source;
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = switch (source.kind) {
      AiSourceKind.pdf => Icons.picture_as_pdf_rounded,
      AiSourceKind.image => Icons.image_rounded,
      AiSourceKind.audio => Icons.graphic_eq_rounded,
    };
    final mb = source.sizeBytes / (1024 * 1024);
    final size = mb >= 1
        ? '${mb.toStringAsFixed(1)} MB'
        : '${(source.sizeBytes / 1024).ceil()} KB';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          if (source.kind == AiSourceKind.image)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(source.path),
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                cacheWidth: 120,
                errorBuilder: (_, _, _) => Icon(icon, color: AppColors.primary),
              ),
            )
          else
            Icon(icon, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  size,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.value,
    required this.options,
    required this.onSelected,
    required this.color,
  });

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onSelected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in options.entries)
          ChoiceChip(
            label: Text(entry.value),
            selected: entry.key == value,
            showCheckmark: false,
            selectedColor: color.withValues(alpha: 0.16),
            side: BorderSide(
              color: entry.key == value
                  ? color
                  : Theme.of(context).dividerColor,
            ),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: entry.key == value ? color : null,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (_) => onSelected(entry.key),
          ),
      ],
    );
  }
}

class _WorkingView extends StatelessWidget {
  const _WorkingView({required this.state});

  final AiCreateState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = AiTypeStyle.of(state.type);
    final uploading = state.phase == AiCreatePhase.uploading;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: style.gradient),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: style.color.withValues(alpha: 0.35),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Icon(
                    uploading ? Icons.cloud_upload_rounded : style.icon,
                    color: Colors.white,
                    size: 50,
                  ),
                )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(
                  begin: 0.94,
                  end: 1.04,
                  duration: 900.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 28),
            Text(
              uploading
                  ? l10n.aiCreateUploading(
                      state.uploadIndex,
                      state.sources.length,
                    )
                  : state.type.working(l10n),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: uploading ? state.uploadProgress : null,
                minHeight: 8,
                color: style.color,
                backgroundColor: style.color.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.aiCreateLeaveHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _FailedView extends StatelessWidget {
  const _FailedView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.aiTryAgain),
              style: FilledButton.styleFrom(minimumSize: const Size(200, 52)),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoSubjects extends StatelessWidget {
  const _NoSubjects({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.menu_book_outlined, size: 56),
            const SizedBox(height: 16),
            Text(l10n.aiNoSubjectsMessage, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: onAdd, child: Text(l10n.aiGoToSubjects)),
          ],
        ),
      ),
    );
  }
}
