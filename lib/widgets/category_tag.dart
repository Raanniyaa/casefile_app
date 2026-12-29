import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

// Jurm ki qism ka chhota kala tag
class CategoryTag extends StatelessWidget {
  final String category;

  const CategoryTag({super.key, required this.category});

  // Har category ka apna icon
  static IconData iconFor(String category) {
    switch (category) {
      case 'Murder':
        return Icons.dangerous;
      case 'Robbery':
        return Icons.money_off;
      case 'Theft':
        return Icons.lock_open;
      case 'Assault':
        return Icons.sports_mma;
      case 'Kidnapping':
        return Icons.directions_car;
      case 'Fraud':
        return Icons.receipt_long;
      case 'Cyber Crime':
        return Icons.computer;
      case 'Drugs':
        return Icons.medication;
      case 'Arson':
        return Icons.local_fire_department;
      case 'Harassment':
        return Icons.report_problem;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.darkBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconFor(category), size: 13, color: AppColors.gold),
          const SizedBox(width: 5),
          Text(
            category,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}