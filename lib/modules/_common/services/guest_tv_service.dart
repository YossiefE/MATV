import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/icons.constant.dart';
import 'package:matv_app/core/config/app.config.dart';
import 'package:matv_app/core/entities/announcement_item.dart';
import 'package:matv_app/core/entities/guest_info.dart';
import 'package:matv_app/core/entities/room_info.dart';
import 'package:matv_app/core/entities/tv_menu_tile.dart';

/// Static data service structured identically to cndroidPOS service layer.
/// In future phases, this service connects to the on-site Guest TV Gateway
/// (never directly to CNET PMS, per architecture Slide 10).
class GuestTvService {
  GuestInfo fetchCurrentGuest() {
    return const GuestInfo(
      displayName: AppConfig.defaultGuestName,
      welcomeSubtitle: AppConfig.defaultWelcomeMessage,
      languageCode: 'EN',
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
    return const [
      TvMenuTile(
        type: TvMenuTileType.liveTv,
        title: 'Live TV',
        subtitle: '48 HD Channels',
        icon: AppIcons.kiLiveTv,
        baseColor: kcBrandGold,
        gradientEndColor: Color(0xFFE08C0D),
        foregroundColor: kcDarkIconOnGold,
        sourceLabel: 'Hotel Headend (Dexin IP / SPTS)',
        previewItems: [
          'Ch 1  ·  EBC News HD',
          'Ch 2  ·  Fana TV',
          'Ch 3  ·  EBS Entertainment',
          'Ch 4  ·  BBC World News',
          'Ch 5  ·  SuperSport Premier',
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.hotelGuide,
        title: 'Hotel guide',
        subtitle: 'Info & Facilities',
        icon: AppIcons.kiHotelGuide,
        baseColor: kcBrandTeal,
        gradientEndColor: Color(0xFF006D67),
        foregroundColor: kcWhite,
        sourceLabel: 'On-site Gateway Cache',
        previewItems: [
          'Wi-Fi  ·  RasHotel-Guest',
          'Breakfast  ·  06:30 – 10:00 (2nd Floor)',
          'Checkout  ·  12:00 PM',
          'Reception  ·  Dial 0',
          'Harar Jugol Heritage Tours',
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.restaurant,
        title: 'Restaurant',
        subtitle: 'Dining Menu',
        icon: AppIcons.kiRestaurant,
        baseColor: kcBrandPurple,
        gradientEndColor: Color(0xFF5A2EC2),
        foregroundColor: kcWhite,
        sourceLabel: 'CNET Menu (via Gateway)',
        previewItems: [
          'Ras Signature Doro Wat',
          'Harari Special Tibs',
          'Fresh Mango & Avocado Juice',
          'Traditional Ethiopian Coffee',
          'Chef’s Grilled Tilapia',
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.roomService,
        title: 'Room service',
        subtitle: 'Order to Room',
        icon: AppIcons.kiRoomService,
        baseColor: kcBrandPurple,
        gradientEndColor: Color(0xFF5628BF),
        foregroundColor: kcWhite,
        sourceLabel: 'Staff Order Queue (POS Sync)',
        previewItems: [
          '24/7 In-Room Dining Available',
          'Express Breakfast Tray',
          'Housekeeping & Extra Towels',
          'Laundry & Pressing Request',
          'Order status updates on TV',
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.myBill,
        title: 'My bill',
        subtitle: 'Room Folio',
        icon: AppIcons.kiMyBill,
        baseColor: kcBrandSlate,
        gradientEndColor: Color(0xFF475569),
        foregroundColor: kcWhite,
        sourceLabel: 'CNET Folio (Read-only)',
        previewItems: [
          'Room 101 charges only',
          'Live balance synchronized at check-in',
          'Express checkout request ready',
          'Data clears automatically at checkout',
        ],
      ),
      TvMenuTile(
        type: TvMenuTileType.messages,
        title: 'Messages',
        subtitle: '1 New Message',
        icon: AppIcons.kiMessages,
        baseColor: kcBrandTeal,
        gradientEndColor: Color(0xFF006D67),
        foregroundColor: kcWhite,
        unreadCount: 1,
        sourceLabel: 'Front Desk (CNET / Admin Panel)',
        previewItems: [
          'Welcome Ms. Hana — Complimentary welcome coffee is available at the lobby lounge until 21:00.',
        ],
      ),
    ];
  }

  List<AnnouncementItem> fetchAnnouncements() {
    return const [
      AnnouncementItem(
        id: 'ann-1',
        message: AppConfig.defaultAnnouncement,
        source: 'Front Desk',
      ),
    ];
  }
}
