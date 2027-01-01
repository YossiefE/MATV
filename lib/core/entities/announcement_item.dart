/// Front-desk announcement or hotel message shown in the bottom banner.
class AnnouncementItem {
  final String id;
  final String message;
  final String source;
  final bool isUrgent;

  const AnnouncementItem({
    required this.id,
    required this.message,
    this.source = 'Front Desk',
    this.isUrgent = false,
  });
}
