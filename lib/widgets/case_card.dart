import 'package:material_ui/material_ui.dart';
import '../models/case_model.dart';
import '../theme/app_theme.dart';
import 'category_tag.dart';
import 'status_chip.dart';

class CaseCard extends StatelessWidget {
  final CaseModel caseItem;
  final VoidCallback onTap;

  const CaseCard({super.key, required this.caseItem, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      caseItem.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(status: caseItem.status),
                ],
              ),
              const SizedBox(height: 8),
              CategoryTag(category: caseItem.category),
              const SizedBox(height: 8),
              Text(
                caseItem.description.isEmpty
                    ? 'No description'
                    : caseItem.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textDark),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 18, color: AppColors.royalBlue),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      caseItem.location.isEmpty
                          ? 'No location'
                          : caseItem.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    caseItem.dateText,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}