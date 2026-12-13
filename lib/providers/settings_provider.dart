import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/app_settings.dart';
import '../data/models/enums.dart';
import '../services/alarm_service.dart';
import '../services/notification_service.dart';

/// Gestiona las preferencias de personalizacion (tema, color, fondo,
/// tipografia, densidad, idioma, bloqueo, resumen diario, etc.).
class SettingsProvider extends ChangeNotifier {
  static const _key = 'app_settings_v1';

  AppSettings _settings = AppSettings();
  AppSettings get settings => _settings;

  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        _settings = AppSettings.decode(raw);
      } catch (_) {
        _settings = AppSettings();
      }
    }
    _loaded = true;
    notifyListeners();
    await _applySideEffects();
  }

  Future<void> update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, _settings.encode());
    await _applySideEffects();
  }

  Future<void> _applySideEffects() async {
    NotificationService.instance.globalSoundEnabled = _settings.globalSoundEnabled;
    NotificationService.instance.globalVibrationEnabled =
        _settings.globalVibrationEnabled;
    await AlarmService.instance.applySettings(_settings);
    await NotificationService.instance.scheduleDailySummary(
      enabled: _settings.dailySummaryEnabled && _settings.notificationsEnabled,
      hour: _settings.dailySummaryHour,
      minute: _settings.dailySummaryMinute,
      title: _settings.language == AppLanguage.es
          ? 'Tu resumen diario'
          : 'Your daily summary',
      body: _settings.language == AppLanguage.es
          ? 'Abre la app para revisar tus recordatorios de hoy.'
          : 'Open the app to review today\'s reminders.',
    );
  }

  // ------------------------------ Helpers ------------------------------

  Future<void> setThemeMode(AppThemeMode m) =>
      update(_settings.copyWith(themeMode: m));
  Future<void> setAccent(int color) =>
      update(_settings.copyWith(accentColorValue: color, useDynamicColor: false));
  Future<void> setDynamic(bool v) =>
      update(_settings.copyWith(useDynamicColor: v));
  Future<void> setThemePreset(String name) =>
      update(_settings.copyWith(themePresetName: name));
  Future<void> setLanguage(AppLanguage l) =>
      update(_settings.copyWith(language: l));
  Future<void> setFontScale(double s) =>
      update(_settings.copyWith(fontScale: s));
  Future<void> setCorner(double r) =>
      update(_settings.copyWith(cornerRadius: r));
  Future<void> setDensity(Density d) =>
      update(_settings.copyWith(density: d));
  Future<void> setCardStyle(CardStyle c) =>
      update(_settings.copyWith(cardStyle: c));
  Future<void> setNavBarStyle(NavBarStyle s) =>
      update(_settings.copyWith(navBarStyle: s));
  Future<void> setSurfaceStyle(SurfaceStyle s) =>
      update(_settings.copyWith(surfaceStyle: s));
  Future<void> setSurfaceBlur(double b) =>
      update(_settings.copyWith(surfaceBlur: b));
  Future<void> setAmbientGlow(bool v) =>
      update(_settings.copyWith(ambientGlow: v));
  Future<void> setBackground(BackgroundType t) =>
      update(_settings.copyWith(backgroundType: t));
  Future<void> setLock({required bool enabled, required LockType type}) =>
      update(_settings.copyWith(lockEnabled: enabled, lockType: type));
  Future<void> completeOnboarding() =>
      update(_settings.copyWith(onboardingCompleted: true));
}
