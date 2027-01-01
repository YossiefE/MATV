import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/icons.constant.dart';
import 'package:matv_app/core/config/app.config.dart';
import 'package:matv_app/core/entities/announcement_item.dart';
import 'package:matv_app/core/entities/guest_info.dart';
import 'package:matv_app/core/entities/room_info.dart';
import 'package:matv_app/core/entities/tv_menu_tile.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';

/// Static data service structured identically to cndroidPOS service layer.
/// Strings resolve dynamically through `LocalizationService` (`en` / `am`).
class GuestTvService {
  GuestInfo fetchCurrentGuest() {
    return GuestInfo(
      displayName: AppConfig.defaultGuestName,
      welcomeSubtitle: 'welcome_subtitle'.tr(),
      languageCode: AppConfig.langLocale.toUpperCase(),
      isCheckedIn: true,
    );
  }

  RoomInfo fetchRoomInfo() {
    return const RoomInfo(
      roomNumber: AppConfig.defaultRoomNumber,
      floor: '1st Floor',
      roomType: 'Deluxe King',
      isGatewayOnline: true,
      isHeadendReady: true,
    );
  }

  List<TvMenuTile> fetchMenuTiles() {
    return [
      TvMenuTile(
        type: TvMenuTileType.liveTv,
        title: 'tile_live_tv'.tr(),
        subtitle: 'tile_live_tv_sub'.tr(),
        icon: AppIcons.kiLiveTv,
        baseColor: kcBrandGold,
        gradientEndColor: const Color(0xFFE08C0D),
        foregroundColor: kcDarkIconOnGold,
        sourceLabel: 'source_live_tv'.tr(),
        previewItems: [
          'preview_tv_1'.tr(),
          'preview_tv_2'.tr(),
          'preview_tv_3'.tr(),
          'preview_tv_4'.tr(),
          'preview_tv_5'.tr(),
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.hotelGuide,
        title: 'tile_hotel_guide'.tr(),
        subtitle: 'tile_hotel_guide_sub'.tr(),
        icon: AppIcons.kiHotelGuide,
        baseColor: kcBrandTeal,
        gradientEndColor: const Color(0xFF006D67),
        foregroundColor: kcWhite,
        sourceLabel: 'source_hotel_guide'.tr(),
        previewItems: [
          'preview_guide_1'.tr(),
          'preview_guide_2'.tr(),
          'preview_guide_3'.tr(),
          'preview_guide_4'.tr(),
          'preview_guide_5'.tr(),
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.restaurant,
        title: 'tile_restaurant'.tr(),
        subtitle: 'tile_restaurant_sub'.tr(),
        icon: AppIcons.kiRestaurant,
        baseColor: kcBrandPurple,
        gradientEndColor: const Color(0xFF5A2EC2),
        foregroundColor: kcWhite,
        sourceLabel: 'source_restaurant'.tr(),
        previewItems: [
          'preview_rest_1'.tr(),
          'preview_rest_2'.tr(),
          'preview_rest_3'.tr(),
          'preview_rest_4'.tr(),
          'preview_rest_5'.tr(),
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.roomService,
        title: 'tile_room_service'.tr(),
        subtitle: 'tile_room_service_sub'.tr(),
        icon: AppIcons.kiRoomService,
        baseColor: kcBrandPurple,
        gradientEndColor: const Color(0xFF5628BF),
        foregroundColor: kcWhite,
        sourceLabel: 'source_room_service'.tr(),
        previewItems: [
          'preview_rs_1'.tr(),
          'preview_rs_2'.tr(),
          'preview_rs_3'.tr(),
          'preview_rs_4'.tr(),
          'preview_rs_5'.tr(),
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.myBill,
        title: 'tile_my_bill'.tr(),
        subtitle: 'tile_my_bill_sub'.tr(),
        icon: AppIcons.kiMyBill,
        baseColor: kcBrandSlate,
        gradientEndColor: const Color(0xFF475569),
        foregroundColor: kcWhite,
        sourceLabel: 'source_my_bill'.tr(),
        previewItems: [
          'preview_bill_1'.tr(),
          'preview_bill_2'.tr(),
          'preview_bill_3'.tr(),
          'preview_bill_4'.tr(),
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.messages,
        title: 'tile_messages'.tr(),
        subtitle: 'tile_messages_sub'.tr(args: ['1']),
        icon: AppIcons.kiMessages,
        baseColor: kcBrandTeal,
        gradientEndColor: const Color(0xFF006D67),
        foregroundColor: kcWhite,
        unreadCount: 1,
        sourceLabel: 'source_messages'.tr(),
        previewItems: [
          'preview_msg_1'.tr(),
        ],
      ),
    ];
  }

  List<AnnouncementItem> fetchAnnouncements() {
    return [
      AnnouncementItem(
        id: 'ann-1',
        message: 'announcement_default'.tr(),
        source: 'front_desk_badge'.tr(),
      ),
    ];
  }
}
