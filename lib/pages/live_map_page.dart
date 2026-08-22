import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../widgets/jeepney_icon.dart';
import 'trip_details_page.dart';

/// Approximate real-world coordinates for the Pampanga towns/landmarks used
/// in this app's sample trip data. Good enough to place markers on a real
/// map; not survey-accurate.
const Map<String, LatLng> _knownPlaces = {
  'san luis': LatLng(15.1667, 120.7667),
  'san fernando': LatLng(15.0294, 120.6890),
  'bacolor': LatLng(15.0181, 120.6667),
  'mexico': LatLng(15.0672, 120.7203),
  'masantol': LatLng(14.9314, 120.6822),
  'sm pampanga': LatLng(15.0453, 120.6851),
  'holy angel': LatLng(15.1449, 120.5936),
  'holy angel university': LatLng(15.1449, 120.5936),
};

LatLng _resolvePlace(String label, LatLng fallback) {
  final key = label.split(',').first.trim().toLowerCase();
  return _knownPlaces[key] ?? fallback;
}

class LiveMapPage extends StatelessWidget {
  final String fromLabel;
  final String toLabel;
  final String routeTitle;
  final String viaLabel;
  final String nextArrival;
  final String availabilityLabel;
  final Color availabilityColor;
  final String passengers;
  final String occupancyLabel;
  final Color occupancyColor;

  const LiveMapPage({
    super.key,
    this.fromLabel = 'San Luis',
    this.toLabel = 'San Fernando',
    this.routeTitle = 'San Luis – San Fernando Jeep',
    this.viaLabel = 'Via Bacolor',
    this.nextArrival = '7–11 min',
    this.availabilityLabel = 'High availability',
    this.availabilityColor = Colors.green,
    this.passengers = '12 / 20',
    this.occupancyLabel = 'Moderate',
    this.occupancyColor = Colors.orange,
  });

  @override
  Widget build(BuildContext context) {
    final origin = _resolvePlace(fromLabel, _knownPlaces['san luis']!);
    final destination = _resolvePlace(toLabel, _knownPlaces['san fernando']!);
    final viaPoint = _knownPlaces['bacolor']!;
    final routePoints = [origin, viaPoint, destination];

    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: _RealRouteMap(
                routePoints: routePoints,
                origin: origin,
                destination: destination,
                viaPoint: viaPoint,
                fromLabel: fromLabel,
                toLabel: toLabel,
                vehicleColor: occupancyColor,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const Text(
                      'Live Map',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.black),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8EFEA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const JeepneyIcon(
                            color: Color(0xFF0F382C),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                routeTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                viaLabel,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Next arrival',
                              style:
                                  TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            Text(
                              nextArrival,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 12,
                                  color: availabilityColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  availabilityLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: availabilityColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Passengers',
                              style:
                                  TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            Text(
                              passengers,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              occupancyLabel,
                              style: TextStyle(
                                fontSize: 11,
                                color: occupancyColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TripDetailsPage(),
                              ),
                            ),
                            child: const Text(
                              'View Details',
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.redAccent),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(
                              const SnackBar(
                                content: Text('Issue reported to dispatch!'),
                              ),
                            ),
                            icon: const Icon(Icons.warning_amber_rounded,
                                size: 18),
                            label: const Text('Report'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The real map background: OpenStreetMap tiles via flutter_map, with the
/// route drawn through actual geographic coordinates.
///
/// Uses the free tile.openstreetmap.org demo server, which is fine for
/// development/low traffic per OSM's tile usage policy
/// (https://operations.osmfoundation.org/policies/tiles/) but should be
/// swapped for a paid tile provider (MapTiler, Stadia Maps, Mapbox, etc.)
/// before any real production rollout.
class _RealRouteMap extends StatelessWidget {
  final List<LatLng> routePoints;
  final LatLng origin;
  final LatLng destination;
  final LatLng viaPoint;
  final String fromLabel;
  final String toLabel;
  final Color vehicleColor;

  const _RealRouteMap({
    required this.routePoints,
    required this.origin,
    required this.destination,
    required this.viaPoint,
    required this.fromLabel,
    required this.toLabel,
    required this.vehicleColor,
  });

  static String _shortPlace(String label) => label.split(',').first.trim();

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(routePoints),
          // Extra bottom padding keeps markers clear of the bottom info
          // card, and top padding clears the back/refresh button row.
          padding: const EdgeInsets.only(
            top: 140,
            bottom: 300,
            left: 50,
            right: 50,
          ),
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.pamana_mobile_app',
        ),
        PolylineLayer(
          polylines: [
            Polyline(
              points: routePoints,
              strokeWidth: 5,
              color: const Color(0xFF1E5242),
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: origin,
              width: 140,
              height: 60,
              child: _originMarker(_shortPlace(fromLabel)),
            ),
            Marker(
              point: viaPoint,
              width: 40,
              height: 40,
              child: _vehicleMarker(),
            ),
            Marker(
              point: destination,
              width: 140,
              height: 70,
              child: _destinationMarker(_shortPlace(toLabel)),
            ),
          ],
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8,
          left: 8,
          child: const _AttributionBadge(),
        ),
      ],
    );
  }

  Widget _originMarker(String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _destinationMarker(String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on, color: Color(0xFFD9534F), size: 32),
        Text(
          label,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _vehicleMarker() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.amber,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const JeepneyIcon(size: 18, color: Colors.black87),
    );
  }
}

class _AttributionBadge extends StatelessWidget {
  const _AttributionBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        '© OpenStreetMap contributors',
        style: TextStyle(fontSize: 9, color: Colors.black54),
      ),
    );
  }
}
