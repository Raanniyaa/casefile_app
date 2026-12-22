import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/custody_model.dart';
import '../providers/custody_provider.dart';
import '../providers/evidence_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide.dart';
import '../widgets/reject_dialog.dart';
import 'evidence_detail_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<CustodyProvider>().loadInbox());
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _accept(CustodyModel log) async {
    final custody = context.read<CustodyProvider>();
    final ok = await custody.respond(log: log, accept: true);
    _showMessage(ok
        ? 'Transfer accepted. The evidence is now with you.'
        : custody.errorMessage ?? 'Something went wrong');
  }

  Future<void> _reject(CustodyModel log) async {
    final note = await askRejectReason(context);
    if (note == null) return;
    if (!mounted) return;
    final custody = context.read<CustodyProvider>();
    final ok = await custody.respond(log: log, accept: false, note: note);
    _showMessage(ok
        ? 'Transfer rejected.'
        : custody.errorMessage ?? 'Something went wrong');
  }

  // Card par tap karke evidence kholo
  Future<void> _open(CustodyModel log) async {
    final evidence =
    await context.read<EvidenceProvider>().findEvidenceById(log.evidenceId);
    if (!mounted) return;
    if (evidence == null) {
      _showMessage('Evidence not found');
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EvidenceDetailScreen(evidence: evidence)),
    );
    if (!mounted) return;
    context.read<CustodyProvider>().loadInbox();
  }

  Widget _card(CustodyModel log) {
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _open(log),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.inventory_2_outlined,
                      color: AppColors.royalBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      log.evidenceType ?? 'Evidence',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD98E04),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Pending',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if ((log.evidenceDescription ?? '').isNotEmpty)
                Text(
                  log.evidenceDescription!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 8),
              Text(
                'From: ${log.fromUser}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text('Reason: ${log.reason}'),
              const SizedBox(height: 4),
              Text(
                log.dateText,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _reject(log),
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text('Reject',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _accept(log),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        backgroundColor: const Color(0xFF2E7D32),
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final custody = context.watch<CustodyProvider>();
    final list = custody.inbox;

    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Requests')),
      body: RefreshIndicator(
        onRefresh: custody.loadInbox,
        child: list.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 140),
            Icon(Icons.inbox_outlined,
                size: 80, color: AppColors.royalBlue),
            SizedBox(height: 12),
            Center(
              child: Text(
                'No pending transfers',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBlue,
                ),
              ),
            ),
            SizedBox(height: 4),
            Center(child: Text('Pull down to refresh')),
          ],
        )
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final log = list[index];
            final delay = index > 5 ? 5 : index;
            return FadeSlide(
              key: ValueKey(log.id),
              ms: 400 + delay * 150,
              child: _card(log),
            );
          },
        ),
      ),
    );
  }
}