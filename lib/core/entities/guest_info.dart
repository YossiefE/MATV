import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';

/// Represents the checked-in guest delivered by the CNET Guest TV Gateway.
class GuestInfo {
  final String displayName;
  final String welcomeSubtitle;
  final String languageCode;
  final bool isCheckedIn;
  final DateTime? checkInDate;

  const GuestInfo({
    required this.displayName,
    required this.welcomeSubtitle,
    this.languageCode = 'EN',
    this.isCheckedIn = true,
    this.checkInDate,
  });

  String get greetingTitle => isCheckedIn
      ? 'welcome_guest'.tr(args: [displayName])
      : 'welcome_default'.tr();
}
