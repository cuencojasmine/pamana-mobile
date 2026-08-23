import 'package:flutter/material.dart';

enum StopType { all, jeepney, tricycle, terminal }

/// Public availability of the (single, prototype) driver, as seen by
/// commuters. Published by [DriverState] whenever the driver's duty/trip
/// status changes — see `driver_state.dart`.
enum DriverAvailabilityStatus { offline, available, onTrip }

extension DriverAvailabilityStatusLabel on DriverAvailabilityStatus {
  String get label => switch (this) {
        DriverAvailabilityStatus.offline => 'Not Available',
        DriverAvailabilityStatus.available => 'Available',
        DriverAvailabilityStatus.onTrip => 'On Trip',
      };

  Color get color => switch (this) {
        DriverAvailabilityStatus.offline => Colors.grey,
        DriverAvailabilityStatus.available => Colors.green,
        DriverAvailabilityStatus.onTrip => Colors.orange,
      };
}

/// Snapshot of a driver's vehicle/route published to the commuter side.
class DriverPublicStatus {
  final DriverAvailabilityStatus status;
  final String vehicleName;
  final String plateNumber;
  final String? routeLabel;
  final int capacity;

  const DriverPublicStatus({
    required this.status,
    required this.vehicleName,
    required this.plateNumber,
    required this.routeLabel,
    required this.capacity,
  });
}

class NearbyStop {
  final String title;
  final String distance;
  final String badgeText;
  final Color badgeColor;
  final String nextArrival;
  final StopType type;

  const NearbyStop({
    required this.title,
    required this.distance,
    required this.badgeText,
    required this.badgeColor,
    required this.nextArrival,
    required this.type,
  });
}

class AlertItem {
  final String id;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final String time;
  final String severity;
  final Color severityColor;

  const AlertItem({
    required this.id,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.time,
    required this.severity,
    required this.severityColor,
  });
}

/// In-memory application state shared across screens. Not persisted —
/// resets when the app restarts.
class AppState extends ChangeNotifier {
  // ---- Plan Trip ----
  String tripFrom = 'San Luis, Pampanga';
  String tripTo = 'San Fernando, Pampanga';
  String departureTime = 'Today, 7:00 AM';

  void updateTrip({required String from, required String to}) {
    tripFrom = from;
    tripTo = to;
    notifyListeners();
  }

  void swapTrip() {
    final temp = tripFrom;
    tripFrom = tripTo;
    tripTo = temp;
    notifyListeners();
  }

  // ---- Nearby Stops ----
  StopType stopFilter = StopType.all;

  final List<NearbyStop> stops = const [
    NearbyStop(
      title: 'San Luis Public Market',
      distance: '200 m',
      badgeText: 'High',
      badgeColor: Colors.green,
      nextArrival: 'Next jeep: 7–10 min',
      type: StopType.jeepney,
    ),
    NearbyStop(
      title: 'San Luis Town Proper',
      distance: '450 m',
      badgeText: 'Medium',
      badgeColor: Colors.orange,
      nextArrival: 'Next tricycle: 12–18 min',
      type: StopType.tricycle,
    ),
    NearbyStop(
      title: 'Brgy. San Rafael Stop',
      distance: '650 m',
      badgeText: 'High',
      badgeColor: Colors.green,
      nextArrival: 'Next jeep: 6–9 min',
      type: StopType.jeepney,
    ),
    NearbyStop(
      title: 'Bacolor Terminal',
      distance: '8.4 km',
      badgeText: 'High',
      badgeColor: Colors.green,
      nextArrival: 'Next jeep: 5–8 min',
      type: StopType.terminal,
    ),
    NearbyStop(
      title: 'SM Pampanga Terminal',
      distance: '10.2 km',
      badgeText: 'Medium',
      badgeColor: Colors.orange,
      nextArrival: 'Next jeep: 10–15 min',
      type: StopType.terminal,
    ),
  ];

  void setStopFilter(StopType type) {
    stopFilter = type;
    notifyListeners();
  }

  List<NearbyStop> get filteredStops => stopFilter == StopType.all
      ? stops
      : stops.where((s) => s.type == stopFilter).toList();

  // ---- Alerts ----
  static List<AlertItem> _sampleAlerts() => const [
        AlertItem(
          id: 'flood_bacolor_bridge',
          icon: Icons.water,
          iconColor: Color(0xFFD9534F),
          title: 'Flood Advisory',
          description:
              'Rising water levels reported along Bacolor Bridge. Expect delays or possible rerouting.',
          time: '10 min ago',
          severity: 'High',
          severityColor: Color(0xFFD9534F),
        ),
        AlertItem(
          id: 'road_maintenance_sf_bacolor',
          icon: Icons.construction,
          iconColor: Colors.orange,
          title: 'Road Maintenance',
          description:
              'Ongoing repair work on San Fernando–Bacolor Rd. One lane open to traffic.',
          time: '45 min ago',
          severity: 'Medium',
          severityColor: Colors.orange,
        ),
        AlertItem(
          id: 'traffic_sm_pampanga',
          icon: Icons.traffic,
          iconColor: Colors.orange,
          title: 'Heavy Traffic',
          description:
              'Congestion building up near SM Pampanga terminal during peak hours.',
          time: '1 hr ago',
          severity: 'Medium',
          severityColor: Colors.orange,
        ),
        AlertItem(
          id: 'route_update_san_rafael',
          icon: Icons.info_outline,
          iconColor: Color(0xFF0F382C),
          title: 'Route Update',
          description:
              'Jeepney route San Luis–Bacolor now includes a stop at Brgy. San Rafael.',
          time: 'Yesterday',
          severity: 'Info',
          severityColor: Color(0xFF0F382C),
        ),
      ];

  final List<AlertItem> _alerts = _sampleAlerts();

  List<AlertItem> get alerts => List.unmodifiable(_alerts);

  void dismissAlert(String id) {
    _alerts.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void refreshAlerts() {
    _alerts
      ..clear()
      ..addAll(_sampleAlerts());
    notifyListeners();
  }

  // ---- Profile ----
  String profileName = 'Juan Dela Cruz';
  String profileEmail = 'juan.delacruz@email.com';

  void updateProfile({required String name, required String email}) {
    if (name.trim().isNotEmpty) profileName = name.trim();
    if (email.trim().isNotEmpty) profileEmail = email.trim();
    notifyListeners();
  }

  // ---- Driver availability (published by the Driver module) ----
  DriverPublicStatus? activeDriver;

  void updateDriverStatus(DriverPublicStatus status) {
    activeDriver = status;
    notifyListeners();
  }

  void clearDriverStatus() {
    activeDriver = null;
    notifyListeners();
  }
}

/// Makes a single [AppState] instance available to the whole widget tree.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}
