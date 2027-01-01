import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/modules/_common/services/localization_service_service.dart';

/// String translation extension mirroring `cndroidPOS/lib/modules/_common/extensions/string_tr_ext.dart`.
extension StringTrExt on String {
  String tr({List<String>? args}) {
    final localizationService = locator<LocalizationService>();
    if (isExistInLanguage()) {
      return localizationService.translate(toLowerCase(), args: args);
    }
    return this;
  }

  bool isExistInLanguage() {
    final localizationService = locator<LocalizationService>();
    return localizationService.isKeyExist(toLowerCase());
  }
}
