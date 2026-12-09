import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Обгортка над Firebase Analytics для реєстрації подій застосунку.
class AnalyticsService {
  AnalyticsService._();

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  static FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  static Future<void> logSignUp(String role) =>
      _safe(() async {
        await _analytics.logSignUp(signUpMethod: 'email');
        await _analytics.setUserProperty(name: 'role', value: role);
      });

  static Future<void> logLogin() =>
      _safe(() => _analytics.logLogin(loginMethod: 'email'));

  static Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      _safe(() => _analytics.logEvent(name: name, parameters: params));

  /// Збій аналітики не повинен впливати на роботу застосунку.
  static Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Analytics error: $e');
    }
  }
}
