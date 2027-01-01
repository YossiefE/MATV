/// Lightweight local preference service mirroring cndroidPOS pattern.
class LocalStorageService {
  String _selectedLanguage = 'EN';

  String get selectedLanguage => _selectedLanguage;

  set selectedLanguage(String lang) {
    _selectedLanguage = lang;
  }
}
