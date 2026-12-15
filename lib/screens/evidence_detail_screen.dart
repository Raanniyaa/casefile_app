import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/evidence_model.dart';
import '../providers/custody_provider.dart';
import '../providers/evidence_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custody_timeline.dart';
import '../widgets/evidence_card.dart';
import '../widgets/fade_slide.dart';
import '../widgets/info_row.dart';
import 'transfer_evidence_screen.dart';
import 'evidence_qr_screen.dart';

class EvidenceDetailScreen extends StatefulWidget {
  final EvidenceModel evidence;

  const EvidenceDetailScreen({super.key, required this.evidence});

  @override
  State<EvidenceDetailScreen> createState() => _EvidenceDetailScreenState();
}

class _EvidenceDetailScreenState extends State<EvidenceDetailScreen> {
  EvidenceModel get evidence => widget.evidence;

  @override
  void initState() {
    super.initState();
    // Screen khulte hi is evidence ki custody history load karo
    Future.microtask(
          () => context.read<CustodyProvider>().loadLogs(evidence.id),
    );
  }

  Future<void> _delete() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete evidence?'),
        content: const Text(
          'This evidence and its custody history will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (sure != true) return;
    if (!mounted) return;

    final ok = await context
        .read<EvidenceProvider>()
        .deleteEvidence(evidence.id, evidence.caseId);
    if (!mounted) return;
    if (ok) Navigator.pop(context);
  }

  Widget _photo() {
    final url = evidence.photoUrl;
    if (url == null) {
      return Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.beige,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              EvidenceCard.iconFor(evidence.type),
              size: 60,
              color: AppColors.royalBlue,
            ),
            const SizedBox(height: 8),
            const Text('No photo attached'),
          ],
        ),
      );
    }

    return Hero(
      tag: 'evidence-photo-${evidence.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          url,
          width: double.infinity,
          height: 260,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const SizedBox(
              height: 260,
              child: Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stack) => const SizedBox(
            height: 260,
            child: Center(child: Icon(Icons.broken_image, size: 50)),
          ),
        ),
      ),
    );
  }

  // "Abhi kis ke paas hai" wala card
  Widget _holderCard(String holder) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkBlue, AppColors.royalBlue],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user_outlined,
              color: AppColors.gold, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current holder',
                  style: TextStyle(color: AppColors.beige, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  holder,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Timeline wala hissa
  List<Widget> _custodySection(CustodyProvider custody) {
    final widgets = <Widget>[
      const SizedBox(height: 8),
      const Row(
        children: [
          Icon(Icons.timeline, color: AppColors.royalBlue),
          SizedBox(width: 8),
          Text(
            'Chain of Custody',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkBlue,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
    ];

    if (custody.isLoading) {
      widgets.add(const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ));
    } else if (custody.errorMessage != null) {
      widgets.add(Center(child: Text(custody.errorMessage!)));
    } else {
      widgets.add(
        CustodyTimeline(
          collectorName: evidence.collectorName,
          collectedDate: evidence.dateText,
          logs: custody.logs,
        ),
      );
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final custody = context.watch<CustodyProvider>();
    final holder = custody.currentHolder(evidence.collectorName);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evidence Details'),
        actions: [
          IconButton(
            tooltip: 'Show QR code',
            icon: const Icon(Icons.qr_code_2),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EvidenceQrScreen(evidence: evidence),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkBlue,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransferEvidenceScreen(
              evidenceId: evidence.id,
              currentHolder: holder,
            ),
          ),
        ),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Transfer Evidence'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          _photo(),
          const SizedBox(height: 16),
          if (!custody.isLoading) FadeSlide(ms: 400, child: _holderCard(holder)),
          FadeSlide(
            ms: 500,
            child: InfoRow(
              icon: EvidenceCard.iconFor(evidence.type),
              label: 'Type',
              value: evidence.type,
            ),
          ),
          FadeSlide(
            ms: 650,
            child: InfoRow(
              icon: Icons.description_outlined,
              label: 'Description',
              value: evidence.description.isEmpty
                  ? 'No description'
                  : evidence.description,
            ),
          ),
          FadeSlide(
            ms: 800,
            child: InfoRow(
              icon: Icons.person_outline,
              label: 'Collected by',
              value: evidence.collectorName,
            ),
          ),
          FadeSlide(
            ms: 950,
            child: InfoRow(
              icon: Icons.access_time,
              label: 'Collected on',
              value: evidence.dateText,
            ),
          ),
          ..._custodySection(custody),
        ],
      ),
    );
  }
}