import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/evidence_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/custody_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide.dart';

class TransferEvidenceScreen extends StatefulWidget {
  final EvidenceModel evidence;

  const TransferEvidenceScreen({super.key, required this.evidence});

  @override
  State<TransferEvidenceScreen> createState() => _TransferEvidenceScreenState();
}

class _TransferEvidenceScreenState extends State<TransferEvidenceScreen> {
  final formKey = GlobalKey<FormState>();
  final reasonCtrl = TextEditingController();
  UserModel? selected;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    // Screen khulte hi users ki list laao
    Future.microtask(() => context.read<UserProvider>().loadUsers());
  }

  @override
  void dispose() {
    reasonCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (selected == null) {
      _showMessage('Please choose who will receive the evidence');
      return;
    }
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);

    final provider = context.read<CustodyProvider>();
    final ok = await provider.requestTransfer(
      evidence: widget.evidence,
      toUser: selected!,
      reason: reasonCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => saving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      _showMessage(provider.errorMessage ?? 'Something went wrong');
    }
  }

  // Ek user ka card
  Widget _userTile(UserModel u) {
    final isSelected = selected?.id == u.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => setState(() => selected = u),
        tileColor: isSelected ? AppColors.royalBlue : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.beige, width: 2),
        ),
        leading: CircleAvatar(
          backgroundColor: isSelected ? Colors.white : AppColors.royalBlue,
          child: Text(
            u.name[0].toUpperCase(),
            style: TextStyle(
              color: isSelected ? AppColors.royalBlue : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          u.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : AppColors.darkBlue,
          ),
        ),
        subtitle: Text(
          u.email,
          style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey),
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: AppColors.gold)
            : null,
      ),
    );
  }

  Widget _usersList() {
    final provider = context.watch<UserProvider>();
    final myId = context.read<AuthProvider>().currentUser?.id;
    final others = provider.users.where((u) => u.id != myId).toList();

    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (others.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.beige, width: 2),
        ),
        child: const Text(
          'No other users yet. Ask a teammate to sign up in the app first.',
        ),
      );
    }

    return Column(children: others.map(_userTile).toList());
  }

  @override
  Widget build(BuildContext context) {
    final custody = context.watch<CustodyProvider>();
    final holder = custody.currentHolderName(widget.evidence);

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
                              holder,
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
                ms: 650,
                child: const Text(
                  'Send to',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeSlide(ms: 800, child: _usersList()),
              const SizedBox(height: 12),
              FadeSlide(
                ms: 950,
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
              const SizedBox(height: 12),
              FadeSlide(
                ms: 1050,
                child: const Text(
                  'The evidence stays with you until the receiver accepts.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlide(
                ms: 1150,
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
                      : const Text('Send Transfer Request',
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