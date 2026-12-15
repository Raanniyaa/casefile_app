import 'package:material_ui/material_ui.dart';
import '../models/evidence_model.dart';
import '../theme/app_theme.dart';

class EvidenceCard extends StatelessWidget {
  final EvidenceModel evidence;
  final VoidCallback onTap;

  const EvidenceCard({super.key, required this.evidence, required this.onTap});

  // Har type ka apna icon
  static IconData iconFor(String type) {
    switch (type) {
      case 'Fingerprint':
        return Icons.fingerprint;
      case 'Weapon':
        return Icons.gavel;
      case 'Document':
        return Icons.description_outlined;
      case 'Digital':
        return Icons.phone_android;
      case 'Clothing':
        return Icons.checkroom;
      case 'Biological':
        return Icons.science_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  // Chhoti si photo ya icon
  Widget _thumbnail() {
    final url = evidence.photoUrl;
    final placeholder = Container(
      color: AppColors.beige,
      child: Icon(iconFor(evidence.type), color: AppColors.royalBlue, size: 32),
    );

    return Hero(
      tag: 'evidence-photo-${evidence.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 70,
          height: 70,
          child: url == null
              ? placeholder
              : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => placeholder,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _thumbnail(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(iconFor(evidence.type),
                            size: 18, color: AppColors.royalBlue),
                        const SizedBox(width: 6),
                        Text(
                          evidence.type,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      evidence.description.isEmpty
                          ? 'No description'
                          : evidence.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'By ${evidence.collectorName}  •  ${evidence.dateText}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}