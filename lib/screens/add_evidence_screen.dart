import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/evidence_model.dart';
import '../providers/evidence_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/evidence_card.dart';
import '../widgets/fade_slide.dart';

class AddEvidenceScreen extends StatefulWidget {
  final String caseId;

  const AddEvidenceScreen({super.key, required this.caseId});

  @override
  State<AddEvidenceScreen> createState() => _AddEvidenceScreenState();
}

class _AddEvidenceScreenState extends State<AddEvidenceScreen> {
  final formKey = GlobalKey<FormState>();
  final descCtrl = TextEditingController();
  String type = EvidenceModel.types.first;
  File? photo;
  bool saving = false;

  @override
  void dispose() {
    descCtrl.dispose();
    super.dispose();
  }

  // Camera ya gallery se photo lo
  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1280,
      );
      if (picked == null) return;
      setState(() => photo = File(picked.path));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the camera or gallery')),
      );
    }
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);

    final provider = context.read<EvidenceProvider>();
    final ok = await provider.addEvidence(
      caseId: widget.caseId,
      type: type,
      description: descCtrl.text.trim(),
      photo: photo,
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

  // Photo ka dabba
  Widget _photoBox() {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.beige, width: 2),
      ),
      child: photo == null
          ? const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_outlined,
              size: 50, color: AppColors.royalBlue),
          SizedBox(height: 8),
          Text('No photo added yet'),
        ],
      )
          : ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.file(photo!, fit: BoxFit.cover),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Evidence')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlide(
                ms: 500,
                child: const Text(
                  'Evidence type',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeSlide(
                ms: 650,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: EvidenceModel.types.map((t) {
                    final selected = type == t;
                    return ChoiceChip(
                      avatar: Icon(
                        EvidenceCard.iconFor(t),
                        size: 18,
                        color: selected ? Colors.white : AppColors.royalBlue,
                      ),
                      label: Text(t),
                      selected: selected,
                      selectedColor: AppColors.royalBlue,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textDark,
                      ),
                      onSelected: (_) => setState(() => type = t),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlide(
                ms: 800,
                child: TextFormField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Describe the evidence'
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              FadeSlide(ms: 950, child: _photoBox()),
              const SizedBox(height: 12),
              FadeSlide(
                ms: 1100,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: const Text('Camera'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Gallery'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              FadeSlide(
                ms: 1250,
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
                      : const Text('Save Evidence',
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