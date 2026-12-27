import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../utils/maps_helper.dart';

class CaseMiniMap extends StatelessWidget {
  final double latitude;
  final double longitude;
  final Color color;

  const CaseMiniMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final point = LatLng(latitude, longitude);

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 190,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: 15,
                // Chhota nakshe sirf dekhne ke liye hai, hilta nahi
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.casefile_app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: Icon(Icons.location_on, size: 48, color: color),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => openInGoogleMaps(context, latitude, longitude),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Open in Maps'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => openInGoogleMaps(
                  context,
                  latitude,
                  longitude,
                  directions: true,
                ),
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 46)),
                icon: const Icon(Icons.directions),
                label: const Text('Directions'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}