import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/custody_model.dart';
import '../models/evidence_model.dart';
import '../providers/auth_provider.dart';
import '../providers/custody_provider.dart';
import '../providers/evidence_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custody_timeline.dart';
import '../widgets/evidence_card.dart';
import '../widgets/fade_slide.dart';
import '../widgets/info_row.dart';
import '../widgets/reject_dialog.dart';
import 'evidence_qr_screen.dart';
import 'transfer_evidence_screen.dart';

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

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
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

  Future<void> _accept(CustodyModel pending) async {
    final custody = context.read<CustodyProvider>();
    final ok = await custody.respond(log: pending, accept: true);
    _showMessage(ok
        ? 'Transfer accepted. You are now the holder.'
        : custody.errorMessage ?? 'Something went wrong');
  }

  Future<void> _reject(CustodyModel pending) async {
    final note = await askRejectReason(context);
    if (note == null) return;
    if (!mounted) return;
    final custody = context.read<CustodyProvider>();
    final ok = await custody.respond(log: pending, accept: false, note: note);
    _showMessage(ok
        ? 'Transfer rejected.'
        : custody.errorMessage ?? 'Something went wrong');
  }

  Future<void> _cancel(CustodyModel pending) async {
    final custody = context.read<CustodyProvider>();
    final ok = await custody.cancelTransfer(pending);
    _showMessage(ok
        ? 'Transfer request cancelled.'
        : custody.errorMessage ?? 'Something went wrong');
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
  Widget _holderCard(String holder, bool iAmHolder) {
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
                Text(
                  iAmHolder ? 'Current holder (you)' : 'Current holder',
                  style: const TextStyle(color: AppColors.beige, fontSize: 12),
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

  // Pending transfer ka peela card
  Widget _pendingCard(
      CustodyModel p, {
        required bool iAmReceiver,
        required bool iAmSender,
      }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD98E04), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.hourglass_top, color: Color(0xFFD98E04)),
              SizedBox(width: 8),
              Text(
                'Transfer pending',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${p.fromUser}  →  ${p.toUser}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text('Reason: ${p.reason}'),
          const SizedBox(height: 12),
          if (iAmReceiver)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _reject(p),
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Reject',
                        style: TextStyle(color: Colors.red)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _accept(p),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      backgroundColor: const Color(0xFF2E7D32),
                    ),
                    icon: const Icon(Icons.check),
                    label: const Text('Accept'),
                  ),
                ),
              ],
            )
          else if (iAmSender)
            TextButton.icon(
              onPressed: () => _cancel(p),
              icon: const Icon(Icons.undo),
              label: const Text('Cancel request'),
            )
          else
            Text(
              'Waiting for ${p.toUser} to respond',
              style: const TextStyle(color: Colors.grey),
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
    final myId = context.read<AuthProvider>().currentUser?.id;

    final holderName = custody.currentHolderName(evidence);
    final holderId = custody.currentHolderId(evidence);
    final pending = custody.pendingLog;

    final iAmHolder = myId != null && holderId == myId;
    final iAmReceiver = pending != null && pending.toUserId == myId;
    final iAmSender = pending != null && pending.fromUserId == myId;

    // Transfer sirf holder bhej sake, aur jab koi Pending na ho
    final canTransfer = iAmHolder && pending == null && !custody.isLoading;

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
      floatingActionButton: canTransfer
          ? FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkBlue,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransferEvidenceScreen(evidence: evidence),
          ),
        ),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Transfer Evidence'),
      )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          _photo(),
          const SizedBox(height: 16),
          if (!custody.isLoading)
            FadeSlide(ms: 400, child: _holderCard(holderName, iAmHolder)),
          if (!custody.isLoading && pending != null)
            _pendingCard(
              pending,
              iAmReceiver: iAmReceiver,
              iAmSender: iAmSender,
            ),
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