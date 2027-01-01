import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';

/// Represents room & device mapping metadata from the on-site Gateway.
class RoomInfo {
  final String roomNumber;
  final String floor;
  final String roomType;
  final bool isGatewayOnline;
  final bool isHeadendReady;

  const RoomInfo({
    required this.roomNumber,
    this.floor = '1st Floor',
    this.roomType = 'Deluxe King',
    this.isGatewayOnline = true,
    this.isHeadendReady = true,
  });

  String get roomLabel => 'room_label'.tr(args: [roomNumber]);
}
