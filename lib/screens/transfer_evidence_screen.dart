import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/custody_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide.dart';

class TransferEvidenceScreen extends StatefulWidget {
  final String evidenceId;
  final String currentHolder;

  const TransferEvidenceScreen({
    super.key,
    required this.evidenceId,
    required this.currentHolder,
  });

  @override
  State<TransferEvidenceScreen> createState() => _TransferEvidenceScreenState();
}

class _TransferEvidenceScreenState extends State<TransferEvidenceScreen> {
  final formKey = GlobalKey<FormState>();
  final toCtrl = TextEditingController();
  final reasonCtrl = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    toCtrl.dispose();
    reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);

    final provider = context.read<CustodyProvider>();
    final ok = await provider.addTransfer(
      evidenceId: widget.evidenceId,
      fromUser: widget.currentHolder,
      toUser: toCtrl.text.trim(),
      reason: reasonCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => saving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Something went wrong')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Evidence')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // From: khud bhara hua
              FadeSlide(
                ms: 500,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.beige, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline,
                          color: AppColors.royalBlue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'From (current holder)',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.currentHolder,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Icon(Icons.arrow_downward, color: AppColors.gold),
              ),
              const SizedBox(height: 8),
              FadeSlide(
                ms: 700,
                child: TextFormField(
                  controller: toCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Transfer to (name)',
                    prefixIcon: Icon(Icons.person_add_alt_1_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter who receives the evidence'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlide(
                ms: 900,
                child: TextFormField(
                  controller: reasonCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Reason for transfer',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.edit_note),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter a reason'
                      : null,
                ),
              ),
              const SizedBox(height: 28),
              FadeSlide(
                ms: 1100,
                child: ElevatedButton(
                  onPressed: saving ? null : _save,
                  child: saving
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text('Confirm Transfer',
                      style: TextStyle(fontSize: 17)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}