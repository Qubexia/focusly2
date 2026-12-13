import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/profile/data/datasources/profile_remote_datasource.dart';

/// Reports the device's IANA timezone (e.g. `Africa/Cairo`) and the app
/// language to the backend.
///
/// The server decides which calendar day a session, a streak or a completed
/// task belongs to. Without this it falls back to UTC, and everything studied
/// after midnight local time gets filed under the previous day. The language
/// is used for server-sent push notifications (study reminders).
class TimezoneSyncService {
  TimezoneSyncService._();

  static final TimezoneSyncService instance = TimezoneSyncService._();

  final ProfileRemoteDataSource _dataSource = ProfileRemoteDataSource();

  String? _lastSyncedTimezone;
  String? _lastSyncedLocale;
  bool _inFlight = false;

  /// Cheap to call on every login/resume: it only hits the API when the
  /// timezone or language actually changed since the last successful sync.
  Future<void> syncIfNeeded() async {
    if (_inFlight) return;
    _inFlight = true;

    try {
      final timezone = await _resolveTimezone();
      final locale = await _resolveLocale();
      final tzChanged = timezone != null && timezone != _lastSyncedTimezone;
      final localeChanged = locale != _lastSyncedLocale;
      if (!tzChanged && !localeChanged) return;

      await _dataSource.updateSettings(
        timezone: tzChanged ? timezone : null,
        locale: localeChanged ? locale : null,
      );
      if (tzChanged) _lastSyncedTimezone = timezone;
      _lastSyncedLocale = locale;
      debugPrint('[TimezoneSync] reported $timezone / $locale');
    } catch (e) {
      // A failed sync just means the server keeps the previous value; the next
      // login or resume tries again.
      debugPrint('[TimezoneSync] failed: $e');
    } finally {
      _inFlight = false;
    }
  }

  /// Forgets the cached values so the next sync always calls the API.
  void reset() {
    _lastSyncedTimezone = null;
    _lastSyncedLocale = null;
  }

  /// Called after the user picks another language in the app.
  Future<void> localeChanged() async {
    _lastSyncedLocale = null;
    await syncIfNeeded();
  }

  Future<String?> _resolveTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      final identifier = info.identifier;
      return identifier.isEmpty ? null : identifier;
    } catch (_) {
      return null;
    }
  }

  /// The language the app is shown in: the user's pick, otherwise the device
  /// language when it's supported, otherwise English.
  Future<String> _resolveLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('app_locale');
      if (saved == 'ar' || saved == 'en') return saved!;
    } catch (_) {}
    final device = PlatformDispatcher.instance.locale.languageCode;
    return device == 'ar' ? 'ar' : 'en';
  }
}
