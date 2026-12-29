import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/case_model.dart';
import '../providers/case_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_tag.dart';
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
  final placeCtrl = TextEditingController(); // GPS mode: jagah ka naam
  final addressCtrl = TextEditingController(); // Address mode: poora pata
  final statuses = ['Open', 'Under Investigation', 'Closed'];
  String status = 'Open';
  String categoryText = '';
  bool saving = false;

  // 'gps' ya 'address'
  String locationMode = 'gps';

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
      status = c.status;
      categoryText = c.category;
      latitude = c.latitude;
      longitude = c.longitude;

      // GPS wala case GPS mode mein, sirf likhi hui jagah wala address mode mein
      if (c.hasGps || c.location.isEmpty) {
        locationMode = 'gps';
        placeCtrl.text = c.location;
      } else {
        locationMode = 'address';
        addressCtrl.text = c.location;
      }
    }
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    placeCtrl.dispose();
    addressCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Likhe hue lafz ko list ki category se milao (chhote/bare letters ka farq nahi)
  String? _matchCategory(String? text) {
    final t = (text ?? '').trim().toLowerCase();
    for (final c in CaseModel.categories) {
      if (c.toLowerCase() == t) return c;
    }
    return null;
  }

  // Agar jagah likhi nahi to coordinates hi bhar do
  void _fillPlaceText(double lat, double lng) {
    if (placeCtrl.text.trim().isEmpty) {
      placeCtrl.text = '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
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
      _fillPlaceText(position.latitude, position.longitude);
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
    _fillPlaceText(result.latitude, result.longitude);
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);

    final isAddress = locationMode == 'address';
    final location = (isAddress ? addressCtrl.text : placeCtrl.text).trim();
    final category = _matchCategory(categoryText) ?? 'Other';

    final provider = context.read<CaseProvider>();
    bool ok;
    if (isEditing) {
      ok = await provider.updateCase(
        id: widget.existing!.id,
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        location: location,
        status: status,
        category: category,
        latitude: isAddress ? null : latitude,
        longitude: isAddress ? null : longitude,
      );
    } else {
      ok = await provider.addCase(
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        location: location,
        status: status,
        category: category,
        latitude: isAddress ? null : latitude,
        longitude: isAddress ? null : longitude,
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

  // Crime category ka box: tap karte hi list, likhne par list chhoti
  Widget _categoryField() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Autocomplete<String>(
          initialValue: TextEditingValue(text: categoryText),
          optionsBuilder: (TextEditingValue value) {
            final q = value.text.trim().toLowerCase();
            if (q.isEmpty) return CaseModel.categories;
            return CaseModel.categories.where((c) => c.toLowerCase().contains(q));
          },
          onSelected: (value) => setState(() => categoryText = value),
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              onChanged: (v) => setState(() => categoryText = v),
              decoration: InputDecoration(
                labelText: 'Crime category',
                hintText: 'Tap to see options, or start typing',
                prefixIcon: Icon(
                  CategoryTag.iconFor(_matchCategory(categoryText) ?? 'Other'),
                ),
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
              validator: (v) => _matchCategory(v) == null
                  ? 'Choose a category from the list'
                  : null,
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 6,
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: constraints.maxWidth,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 260),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final option = options.elementAt(index);
                        return ListTile(
                          leading: Icon(
                            CategoryTag.iconFor(option),
                            color: AppColors.royalBlue,
                          ),
                          title: Text(option),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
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

  // Location ka hissa: GPS ya Address
  Widget _locationSection() {
    final isGps = locationMode == 'gps';

    Widget modeChip(String mode, String label, IconData icon) {
      final selected = locationMode == mode;
      return ChoiceChip(
        avatar: Icon(
          icon,
          size: 18,
          color: selected ? Colors.white : AppColors.royalBlue,
        ),
        label: Text(label),
        selected: selected,
        selectedColor: AppColors.royalBlue,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.textDark,
        ),
        onSelected: (_) => setState(() => locationMode = mode),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Location',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.darkBlue,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            modeChip('gps', 'GPS / Map', Icons.gps_fixed),
            modeChip('address', 'Address', Icons.home_outlined),
          ],
        ),
        const SizedBox(height: 12),
        if (isGps) ...[
          TextFormField(
            controller: placeCtrl,
            decoration: const InputDecoration(
              labelText: 'Place name (optional)',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 12),
          _gpsBox(),
        ] else ...[
          TextFormField(
            controller: addressCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Complete address',
              hintText: 'House / street, area or sector, city, province',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.home_outlined),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter the complete address'
                : null,
          ),
          const SizedBox(height: 6),
          const Text(
            'GPS coordinates are not saved when you use an address, so this case will not appear on the map.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ],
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
              FadeSlide(ms: 650, child: _categoryField()),
              const SizedBox(height: 16),
              FadeSlide(
                ms: 800,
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
              const SizedBox(height: 20),
              FadeSlide(ms: 950, child: _locationSection()),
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