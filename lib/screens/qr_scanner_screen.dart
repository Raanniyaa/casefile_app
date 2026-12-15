import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../providers/evidence_provider.dart';
import '../theme/app_theme.dart';
import 'evidence_detail_screen.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool handled = false; // ek QR ko baar baar na parhe
  bool loading = false;

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Thori der baad dobara scan karne do
  Future<void> _resetAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      handled = false;
      loading = false;
    });
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (handled) return;
    if (capture.barcodes.isEmpty) return;
    final value = capture.barcodes.first.rawValue;
    if (value == null) return;

    handled = true;
    setState(() => loading = true);

    // Hamara QR "casefile:" se shuru hota hai
    if (!value.startsWith('casefile:')) {
      _showMessage('This is not a Casefile evidence QR code');
      _resetAfterDelay();
      return;
    }

    final id = value.substring('casefile:'.length);
    final evidence = await context.read<EvidenceProvider>().findEvidenceById(id);

    if (!mounted) return;
    if (evidence == null) {
      _showMessage('Evidence not found');
      _resetAfterDelay();
      return;
    }

    // Scanner band karke evidence kholo
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EvidenceDetailScreen(evidence: evidence),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Evidence QR')),
      body: Stack(
        children: [
          MobileScanner(onDetect: _onDetect),
          // Beech mein sunehri frame
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gold, width: 4),
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          // Neeche hidayat
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.darkBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Point the camera at an evidence QR code',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          // Dhoondte waqt spinner
          if (loading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}