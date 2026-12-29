import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/case_model.dart';
import '../providers/case_provider.dart';
import '../providers/evidence_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/case_mini_map.dart';
import '../widgets/category_tag.dart';
import '../widgets/evidence_card.dart';
import '../widgets/fade_slide.dart';
import '../widgets/info_row.dart';
import '../widgets/status_chip.dart';
import 'add_edit_case_screen.dart';
import 'add_evidence_screen.dart';
import 'evidence_detail_screen.dart';

class CaseDetailScreen extends StatefulWidget {
  final String caseId;

  const CaseDetailScreen({super.key, required this.caseId});

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Screen khulte hi is case ki evidence load karo
    Future.microtask(
          () => context.read<EvidenceProvider>().loadEvidence(widget.caseId),
    );
  }

  Future<void> _delete(CaseModel item) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete case?'),
        content: const Text('This will also delete all evidence in this case.'),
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

    final ok = await context.read<CaseProvider>().deleteCase(item.id);
    if (!mounted) return;
    if (ok) Navigator.pop(context);
  }

  // Evidence wala hissa
  List<Widget> _evidenceSection(EvidenceProvider ev) {
    final widgets = <Widget>[
      FadeSlide(
        ms: 1250,
        child: Row(
          children: [
            const Icon(Icons.inventory_2_outlined, color: AppColors.royalBlue),
            const SizedBox(width: 8),
            Text(
              'Evidence (${ev.evidenceList.length})',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
    ];

    if (ev.isLoading) {
      widgets.add(const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ));
    } else if (ev.errorMessage != null) {
      widgets.add(Center(child: Text(ev.errorMessage!)));
    } else if (ev.evidenceList.isEmpty) {
      widgets.add(
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.beige, width: 2),
          ),
          child: const Column(
            children: [
              Icon(Icons.inventory_2_outlined,
                  size: 48, color: AppColors.royalBlue),
              SizedBox(height: 8),
              Text('No evidence logged yet'),
              SizedBox(height: 4),
              Text(
                'Tap "Add Evidence" to record the first item',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    } else {
      for (final e in ev.evidenceList) {
        widgets.add(
          FadeSlide(
            key: ValueKey(e.id),
            ms: 500,
            child: EvidenceCard(
              evidence: e,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EvidenceDetailScreen(evidence: e),
                ),
              ),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final matches = context
        .watch<CaseProvider>()
        .cases
        .where((c) => c.id == widget.caseId)
        .toList();

    if (matches.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final item = matches.first;
    final ev = context.watch<EvidenceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Case Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddEditCaseScreen(existing: item),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(item),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkBlue,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddEvidenceScreen(caseId: item.id),
          ),
        ),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Add Evidence'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          // Case ka naam wala card
          FadeSlide(
            ms: 500,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.darkBlue, AppColors.royalBlue],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.folder_open,
                      color: AppColors.gold, size: 40),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Status aur category
          FadeSlide(
            ms: 650,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                const Text(
                  'Status:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                StatusChip(status: item.status),
                CategoryTag(category: item.category),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Description
          FadeSlide(
            ms: 800,
            child: InfoRow(
              icon: Icons.description_outlined,
              label: 'Description',
              value: item.description.isEmpty
                  ? 'No description'
                  : item.description,
            ),
          ),
          // Location
          FadeSlide(
            ms: 950,
            child: InfoRow(
              icon: Icons.location_on_outlined,
              label: item.hasGps ? 'Location' : 'Address',
              value: item.location.isEmpty ? 'No location' : item.location,
            ),
          ),
          // GPS coordinates aur chhota nakshe (sirf jab GPS save ho)
          if (item.hasGps)
            FadeSlide(
              ms: 1025,
              child: InfoRow(
                icon: Icons.my_location,
                label: 'GPS coordinates',
                value: item.gpsText,
              ),
            ),
          if (item.hasGps)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CaseMiniMap(
                latitude: item.latitude!,
                longitude: item.longitude!,
                color: StatusChip.colorFor(item.status),
              ),
            ),
          // Created on
          FadeSlide(
            ms: 1100,
            child: InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Created on',
              value: item.dateText,
            ),
          ),
          const SizedBox(height: 12),
          // Evidence ki list
          ..._evidenceSection(ev),
        ],
      ),
    );
  }
}