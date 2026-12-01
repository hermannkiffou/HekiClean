import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  static const _storageKey = 'heki_locale';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  bool _didChooseLanguage = false;

  @override
  Locale build() {
    _restoreLocale();
    return const Locale('fr', 'FR');
  }

  Future<void> _restoreLocale() async {
    try {
      final language = await _storage.read(key: _storageKey);
      if (!_didChooseLanguage && (language == 'fr' || language == 'en')) {
        final selectedLanguage = language!;
        state = Locale(
          selectedLanguage,
          selectedLanguage == 'fr' ? 'FR' : 'US',
        );
      }
    } catch (_) {
      // Keep French as the default if secure storage is unavailable.
    }
  }

  Future<void> setLanguage(String language) async {
    if (language != 'fr' && language != 'en') return;
    _didChooseLanguage = true;
    state = Locale(language, language == 'fr' ? 'FR' : 'US');
    try {
      await _storage.write(key: _storageKey, value: language);
    } catch (_) {
      // The selected language remains active for the current session.
    }
  }
}
