import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/case_model.dart';
import '../providers/case_provider.dart';
import '../theme/app_theme.dart';
import '../utils/maps_helper.dart';
import '../widgets/status_chip.dart';
import 'case_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng? _myPosition;
  bool _locating = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Meri jagah par jao
  Future<void> _goToMyLocation() async {
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showMessage('Please turn on Location (GPS) on your phone');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage('Location permission is needed');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;

      final point = LatLng(position.latitude, position.longitude);
      setState(() => _myPosition = point);
      _mapController.move(point, 15);
    } catch (e) {
      debugPrint('goToMyLocation error: $e');
      _showMessage('Could not get your location');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  // Pin dabane par case ka card
  void _showCase(CaseModel c) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    c.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(status: c.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 18, color: AppColors.royalBlue),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(c.location.isEmpty ? 'No location' : c.location),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'GPS: ${c.gpsText}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => openInGoogleMaps(
                      context,
                      c.latitude!,
                      c.longitude!,
                      directions: true,
                    ),
                    icon: const Icon(Icons.directions),
                    label: const Text('Directions'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CaseDetailScreen(caseId: c.id),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                    ),
                    icon: const Icon(Icons.folder_open),
                    label: const Text('View case'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Rang ki wazahat (legend)
  Widget _legend() {
    const items = ['Open', 'Under Investigation', 'Closed'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 4,
        children: items.map((s) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 12, color: StatusChip.colorFor(s)),
              const SizedBox(width: 4),
              Text(s, style: const TextStyle(fontSize: 12)),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cases = context
        .watch<CaseProvider>()
        .cases
        .where((c) => c.hasGps)
        .toList();

    if (cases.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cases Map')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.map_outlined, size: 80, color: AppColors.royalBlue),
                SizedBox(height: 12),
                Text(
                  'No cases with a GPS location yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Add a location to a case using "My location" or "Pick on map".',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final points = cases.map((c) => LatLng(c.latitude!, c.longitude!)).toList();

    // Ek case ho to uspar zoom, kai hon to sab ko nakshe mein samao
    final options = points.length == 1
        ? MapOptions(initialCenter: points.first, initialZoom: 15)
        : MapOptions(
      initialCameraFit: CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(60),
        maxZoom: 16,
      ),
    );

    final markers = <Marker>[
      for (final c in cases)
        Marker(
          point: LatLng(c.latitude!, c.longitude!),
          width: 48,
          height: 48,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: () => _showCase(c),
            child: Icon(
              Icons.location_on,
              size: 48,
              color: StatusChip.colorFor(c.status),
            ),
          ),
        ),
      if (_myPosition != null)
        Marker(
          point: _myPosition!,
          width: 26,
          height: 26,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Cases Map')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkBlue,
        onPressed: _locating ? null : _goToMyLocation,
        child: _locating
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
            : const Icon(Icons.my_location),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: options,
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.casefile_app',
              ),
              MarkerLayer(markers: markers),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          Positioned(top: 12, left: 12, right: 12, child: _legend()),
        ],
      ),
    );
  }
}