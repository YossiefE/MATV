import 'package:flutter/material.dart';

enum TvMenuTileType {
  liveTv,
  hotelGuide,
  restaurant,
  roomService,
  myBill,
  messages,
}

/// Entity representing a home launcher tile on the Guest TV screen.
class TvMenuTile {
  final TvMenuTileType type;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color baseColor;
  final Color gradientEndColor;
  final Color foregroundColor;
  final int unreadCount;
  final String sourceLabel;
  final List<String> previewItems;

  const TvMenuTile({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.baseColor,
    required this.gradientEndColor,
    this.foregroundColor = Colors.white,
    this.unreadCount = 0,
    required this.sourceLabel,
    this.previewItems = const [],
  });
}
