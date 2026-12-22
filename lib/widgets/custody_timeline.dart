import 'package:material_ui/material_ui.dart';
import '../models/custody_model.dart';
import '../theme/app_theme.dart';
import 'fade_slide.dart';

// Timeline ki ek line
class _TimelineItem {
  final String title;
  final String subtitle;
  final String date;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String? badge;
  final String? extra;

  _TimelineItem({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.icon,
    required this.color,
    required this.iconColor,
    this.badge,
    this.extra,
  });
}

class CustodyTimeline extends StatelessWidget {
  final String collectorName;
  final String collectedDate;
  final List<CustodyModel> logs; // purane pehle

  const CustodyTimeline({
    super.key,
    required this.collectorName,
    required this.collectedDate,
    required this.logs,
  });

  static const Color _green = Color(0xFF2E7D32);
  static const Color _red = Color(0xFFC62828);
  static const Color _orange = Color(0xFFD98E04);

  // Ek transfer ko timeline ki line mein badlo
  _TimelineItem _itemFor(CustodyModel l) {
    Color color;
    IconData icon;
    String badge;

    if (l.isAccepted) {
      color = _green;
      icon = Icons.check;
      badge = 'Accepted';
    } else if (l.isRejected) {
      color = _red;
      icon = Icons.close;
      badge = 'Rejected';
    } else {
      color = _orange;
      icon = Icons.hourglass_top;
      badge = 'Pending';
    }

    String? extra;
    if (l.isRejected && (l.responseNote ?? '').isNotEmpty) {
      extra = 'Rejected because: ${l.responseNote}';
    }

    final answered =
    l.respondedAt == null ? '' : '\nAnswered on ${l.respondedText}';

    return _TimelineItem(
      title: '${l.fromUser}  →  ${l.toUser}',
      subtitle: l.reason.isEmpty ? 'No reason given' : l.reason,
      date: 'Requested on ${l.dateText}$answered',
      icon: icon,
      color: color,
      iconColor: Colors.white,
      badge: badge,
      extra: extra,
    );
  }

  Widget _row(int index, _TimelineItem item, bool isLast) {
    return FadeSlide(
      ms: 400 + index * 200,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Baayein taraf gol nishan aur lakeer
            SizedBox(
              width: 34,
              child: Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon, size: 18, color: item.iconColor),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 3,
                        color: const Color(0xFFB7C3E8),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Daayein taraf likhai
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    if (item.badge != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: item.color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(item.subtitle),
                    if (item.extra != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.extra!,
                        style: const TextStyle(color: _red),
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      item.date,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = <_TimelineItem>[
      _TimelineItem(
        title: 'Collected by $collectorName',
        subtitle: 'Evidence was logged in the system',
        date: collectedDate,
        icon: Icons.inventory_2_outlined,
        color: AppColors.gold,
        iconColor: AppColors.darkBlue,
      ),
      ...logs.map(_itemFor),
    ];

    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _row(i, items[i], i == items.length - 1),
      ],
    );
  }
}