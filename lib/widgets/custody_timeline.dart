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

  _TimelineItem({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.icon,
    required this.color,
    required this.iconColor,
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
                    const SizedBox(height: 2),
                    Text(item.subtitle),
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
      ...logs.map(
            (l) => _TimelineItem(
          title: '${l.fromUser}  →  ${l.toUser}',
          subtitle: l.reason.isEmpty ? 'No reason given' : l.reason,
          date: l.dateText,
          icon: Icons.swap_horiz,
          color: AppColors.royalBlue,
          iconColor: Colors.white,
        ),
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _row(i, items[i], i == items.length - 1),
      ],
    );
  }
}