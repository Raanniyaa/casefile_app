import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/evidence_model.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide.dart';

class EvidenceQrScreen extends StatelessWidget {
  final EvidenceModel evidence;

  const EvidenceQrScreen({super.key, required this.evidence});

  @override
  Widget build(BuildContext context) {
    // QR ke andar yeh text hoga
    final qrData = 'casefile:${evidence.id}';

    return Scaffold(
      appBar: AppBar(title: const Text('Evidence QR Code')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          FadeSlide(
            ms: 500,
            child: Text(
              evidence.type,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
          ),
          const SizedBox(height: 6),
          FadeSlide(
            ms: 650,
            child: Text(
              evidence.description.isEmpty
                  ? 'No description'
                  : evidence.description,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 24),
          // QR halka sa bara hokar aayega
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.elasticOut,
            builder: (context, value, child) =>
                Transform.scale(scale: value, child: child),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.gold, width: 3),
                ),
                child: QrImageView(
                  data: qrData,
                  size: 240,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeSlide(
            ms: 1000,
            child: const Text(
              'Print this code or take a screenshot and attach it to the evidence bag. '
                  'Scanning it from the home screen opens this evidence directly.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}