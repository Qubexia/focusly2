import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../core/localization/app_l10n.dart';
import '../core/localization/locale_cubit.dart';
import '../core/services/deep_link_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/timezone_sync_service.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_event_state.dart';
import '../features/coins/presentation/cubit/coins_cubit.dart';
import 'router.dart';

class ZakerlyApp extends StatefulWidget {
  const ZakerlyApp({super.key});

  @override
  State<ZakerlyApp> createState() => _ZakerlyAppState();
}

class _ZakerlyAppState extends State<ZakerlyApp> with WidgetsBindingObserver {
  AuthBloc? _authBloc;
  CoinsCubit? _coinsCubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkService.instance.initialize(appRouter);
      // Re-request on first frame so Android shows the permission sheet over
      // a visible activity — startup calls in main() often fail on release APKs.
      if (Platform.isAndroid) {
        NotificationService().ensureReadyForScheduling(requestIfMissing: true);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DeepLinkService.instance.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshOnResume();
      if (Platform.isAndroid) {
        NotificationService().ensureReadyForScheduling(requestIfMissing: false);
      }
    }
  }

  void _refreshOnResume() {
    final authBloc = _authBloc;
    if (authBloc == null) return;
    if (authBloc.state is! AuthAuthenticated) return;
    // Catches a timezone that changed while the app was backgrounded (travel,
    // DST, a manual clock change).
    TimezoneSyncService.instance.syncIfNeeded();
    _coinsCubit?.refreshWallet();
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state is AuthAuthenticated) {
      // Reading the wallet also grants the one-time welcome coins.
      context.read<CoinsCubit>().refreshWallet();
      // The server files sessions, streaks and tasks by the user's calendar
      // day, so it needs to know which calendar that is.
      TimezoneSyncService.instance.syncIfNeeded();
    } else if (state is AuthUnauthenticated) {
      TimezoneSyncService.instance.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final bloc = AuthBloc();
            _authBloc = bloc;
            return bloc;
          },
        ),
        BlocProvider(create: (_) {
          final cubit = CoinsCubit();
          _coinsCubit = cubit;
          return cubit;
        }),
        BlocProvider(create: (_) => LocaleCubit()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                current is AuthAuthenticated &&
                (previous is! AuthAuthenticated ||
                    previous.user.id != current.user.id),
            listener: _onAuthStateChanged,
          ),
          // The listener above only sees sign-ins; drop the wallet on sign-out
          // so the next account never sees the previous one's balance.
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous is AuthAuthenticated && current is AuthUnauthenticated,
            listener: (context, _) => context.read<CoinsCubit>().reset(),
          ),
        ],
        child: BlocBuilder<LocaleCubit, Locale?>(
          builder: (context, locale) => MaterialApp.router(
            title: 'Zakerly',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.system,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: appRouter,
            builder: (context, child) {
              // Keep context-free layers (cubits/services) in sync with the
              // locale Flutter actually resolved for the UI.
              AppL10n.update(Localizations.localeOf(context));
              return child ?? const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
