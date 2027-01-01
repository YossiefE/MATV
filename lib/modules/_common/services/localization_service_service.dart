import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/core/config/app.config.dart';

/// LocalizationService mirroring `cndroidPOS/lib/modules/_common/services/localization_service_service.dart`.
class LocalizationService {
  List<Map<String, dynamic>> supportedLangs = [];
  Locale _currentLocale = const Locale('en');
  Map<String, String> _localizedStrings = {};
  Map<String, dynamic> _allLangsData = {};

  Locale get currentLocale => _currentLocale;

  String get currentLangShort {
    final code = _currentLocale.languageCode;
    final match = supportedLangs.firstWhere(
      (l) => l['code'] == code,
      orElse: () => {'short': code.toUpperCase()},
    );
    return (match['short'] ?? code.toUpperCase()).toString();
  }

  Future<Map<String, dynamic>> _initialize() async {
    return await _loadFromAsset();
  }

  Future<void> load(Locale locale) async {
    _currentLocale = locale;
    if (_allLangsData.isEmpty) {
      final jsonMap = await _initialize();
      _processLang(jsonMap);
    }

    final langCode = _currentLocale.languageCode;
    final fallbackCode = supportedLangs.isNotEmpty
        ? supportedLangs.first['code'].toString()
        : 'en';
    final langData = Map<String, dynamic>.from(
      _allLangsData[langCode] ?? _allLangsData[fallbackCode] ?? {},
    );

    _localizedStrings =
        langData.map((key, value) => MapEntry(key, value.toString()));

    AppConfig.langLocale = locale.languageCode;
  }

  Future<Map<String, dynamic>> _loadFromAsset() async {
    final jsonString =
        await rootBundle.loadString('assets/l10n/lang.corpus.json');
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    return jsonMap;
  }

  void _processLang(Map<String, dynamic> jsonMap) {
    _allLangsData = jsonMap['langs'] ?? {};
    supportedLangs = List<Map<String, dynamic>>.from(jsonMap['supportedLangs']);
  }

  String translate(String key, {List<String>? args}) {
    String value = _localizedStrings[key] ?? key;

    if (args != null && args.isNotEmpty) {
      for (int i = 0; i < args.length; i++) {
        value = value.replaceAll('{$i}', args[i]);
      }
    }

    return value;
  }

  bool isKeyExist(String key) {
    return _localizedStrings.containsKey(key);
  }

  static LocalizationService of(BuildContext context) {
    return Localizations.of<LocalizationService>(context, LocalizationService)!;
  }

  static const LocalizationsDelegate<LocalizationService> delegate =
      _AppLocalizationsDelegate();
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<LocalizationService> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'am'].contains(locale.languageCode);

  @override
  Future<LocalizationService> load(Locale locale) {
    final service = locator<LocalizationService>();
    if (service._allLangsData.isNotEmpty &&
        service.currentLocale.languageCode == locale.languageCode) {
      return SynchronousFuture<LocalizationService>(service);
    }
    return service.load(locale).then((_) => service);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
