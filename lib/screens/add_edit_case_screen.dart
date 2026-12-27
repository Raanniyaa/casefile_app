import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/case_model.dart';
import '../providers/case_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide.dart';
import '../widgets/status_chip.dart';
import 'pick_location_screen.dart';

class AddEditCaseScreen extends StatefulWidget {
  final CaseModel? existing; // null = naya case

  const AddEditCaseScreen({super.key, this.existing});

  @override
  State<AddEditCaseScreen> createState() => _AddEditCaseScreenState();
}

class _AddEditCaseScreenState extends State<AddEditCaseScreen> {
  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final statuses = ['Open', 'Under Investigation', 'Closed'];
  String status = 'Open';
  bool saving = false;

  // GPS
  double? latitude;
  double? longitude;
  bool locating = false;

  bool get isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    if (c != null) {
      titleCtrl.text = c.title;
      descCtrl.text = c.description;
      locationCtrl.text = c.location;
      status = c.status;
      latitude = c.latitude;
      longitude = c.longitude;
    }
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    locationCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Agar location likhi nahi to coordinates hi bhar do
  void _fillLocationText(double lat, double lng) {
    if (locationCtrl.text.trim().isEmpty) {
      locationCtrl.text = '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
    }
  }

  // Phone ki GPS location lo
  Future<void> _getLocation() async {
    setState(() => locating = true);
    try {
      // 1. Kya phone ka location (GPS) on hai?
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showMessage('Please turn on Location (GPS) on your phone');
        return;
      }

      // 2. Kya app ko permission mili hai?
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage('Location permission is needed to tag the location');
        return;
      }

      // 3. Ab asli location lo
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      if (!mounted) return;
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
      });
      _fillLocationText(position.latitude, position.longitude);
    } catch (e) {
      debugPrint('getLocation error: $e');
      _showMessage('Could not get your location. Please try again.');
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  // Nakshe par jagah chuno
  Future<void> _pickOnMap() async {
    final start = (latitude != null && longitude != null)
        ? LatLng(latitude!, longitude!)
        : null;

    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(builder: (_) => PickLocationScreen(initial: start)),
    );

    if (result == null || !mounted) return;
    setState(() {
      latitude = result.latitude;
      longitude = result.longitude;
    });
    _fillLocationText(result.latitude, result.longitude);
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);

    final provider = context.read<CaseProvider>();
    bool ok;
    if (isEditing) {
      ok = await provider.updateCase(
        id: widget.existing!.id,
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        location: locationCtrl.text.trim(),
        status: status,
        latitude: latitude,
        longitude: longitude,
      );
    } else {
      ok = await provider.addCase(
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        location: locationCtrl.text.trim(),
        status: status,
        latitude: latitude,
        longitude: longitude,
      );
    }

    if (!mounted) return;
    setState(() => saving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      _showMessage(provider.errorMessage ?? 'Something went wrong');
    }
  }

  // GPS wala dabba
  Widget _gpsBox() {
    final hasGps = latitude != null && longitude != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.beige, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasGps)
            Row(
              children: [
                const Icon(Icons.my_location, color: AppColors.royalBlue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'GPS: ${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() {
                    latitude = null;
                    longitude = null;
                  }),
                ),
              ],
            )
          else
            const Text(
              'No GPS location tagged yet',
              style: TextStyle(color: Colors.grey),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: locating ? null : _getLocation,
                  icon: locating
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.gps_fixed),
                  label: Text(locating ? 'Locating...' : 'My location'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickOnMap,
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Pick on map'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Case' : 'New Case')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlide(
                ms: 500,
                child: TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Case title',
                    prefixIcon: Icon(Icons.folder_open),
                  ),
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlide(
                ms: 700,
                child: TextFormField(
                  controller: descCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FadeSlide(
                ms: 900,
                child: TextFormField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlide(ms: 1000, child: _gpsBox()),
              const SizedBox(height: 20),
              FadeSlide(
                ms: 1100,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: statuses.map((s) {
                        return ChoiceChip(
                          label: Text(s),
                          selected: status == s,
                          selectedColor: StatusChip.colorFor(s),
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: status == s ? Colors.white : AppColors.textDark,
                          ),
                          onSelected: (_) => setState(() => status = s),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              FadeSlide(
                ms: 1300,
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
                      : Text(
                    isEditing ? 'Update Case' : 'Save Case',
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}