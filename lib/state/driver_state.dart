import 'package:flutter/material.dart';

import 'app_state.dart';

enum TripStatus { idle, active }

class DriverRoute {
  final String id;
  final String label;

  const DriverRoute({required this.id, required this.label});
}

class TripRecord {
  final String routeLabel;
  final String dayLabel;
  final String startTime;
  final String duration;

  const TripRecord({
    required this.routeLabel,
    required this.dayLabel,
    required this.startTime,
    required this.duration,
  });
}

class IssueReport {
  final String type;
  final String description;
  final DateTime reportedAt;

  const IssueReport({
    required this.type,
    required this.description,
    required this.reportedAt,
  });
}

/// In-memory state for the Driver module. Not persisted, not connected to
/// a backend yet — GPS values here are placeholders for the later realtime
/// phase (Supabase), not real device data.
///
/// The driver's workflow is intentionally limited to a handful of taps
/// (toggle availability, start trip, end trip) since a driver should not be
/// expected to keep operating the app while driving. There is no manual
/// passenger counter — the commuter side only ever sees static vehicle
/// capacity plus a live available/on-trip/offline status.
class DriverState extends ChangeNotifier {
  // ---- Profile ----
  String driverName = 'Juan Dela Cruz';
  String vehicleName = 'Jeepney 001';
  String plateNumber = 'ABC 123';
  String operatorName = 'San Luis Transport Cooperative';

  // ---- Assigned routes ----
  final List<DriverRoute> assignedRoutes = const [
    DriverRoute(id: 'r1', label: 'San Luis → San Fernando'),
    DriverRoute(id: 'r2', label: 'San Fernando → San Luis'),
  ];

  DriverRoute? selectedRoute;

  void selectRoute(DriverRoute route) {
    selectedRoute = route;
    notifyListeners();
    _publishStatus();
  }

  // ---- Availability / trip ----
  bool acceptingPassengers = false;
  TripStatus tripStatus = TripStatus.idle;
  DateTime? tripStartTime;
  static const int vehicleCapacity = 20;

  /// GPS is tracked automatically while a trip is active — the driver never
  /// toggles this manually.
  bool get gpsTracking => tripStatus == TripStatus.active;

  bool get canStartTrip =>
      acceptingPassengers &&
      selectedRoute != null &&
      tripStatus == TripStatus.idle;

  DriverAvailabilityStatus get availabilityStatus {
    if (tripStatus == TripStatus.active) return DriverAvailabilityStatus.onTrip;
    if (acceptingPassengers) return DriverAvailabilityStatus.available;
    return DriverAvailabilityStatus.offline;
  }

  void setAcceptingPassengers(bool value) {
    if (tripStatus == TripStatus.active) return;
    acceptingPassengers = value;
    notifyListeners();
    _publishStatus();
  }

  void startTrip() {
    if (!canStartTrip) return;
    tripStatus = TripStatus.active;
    tripStartTime = DateTime.now();
    notifyListeners();
    _publishStatus();
  }

  /// Ends the active trip and archives it into [tripHistory]. Returns the
  /// completed record so the caller can show a summary.
  TripRecord endTrip() {
    final start = tripStartTime ?? DateTime.now();
    final duration = DateTime.now().difference(start);
    final minutes = duration.inMinutes < 1 ? 1 : duration.inMinutes;
    final record = TripRecord(
      routeLabel: selectedRoute?.label ?? 'Unknown route',
      dayLabel: 'Today',
      startTime: formatTime(start),
      duration: '$minutes min',
    );
    tripHistory.insert(0, record);

    tripStatus = TripStatus.idle;
    tripStartTime = null;
    notifyListeners();
    _publishStatus();
    return record;
  }

  static String formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  // ---- Trip history (sample data) ----
  final List<TripRecord> tripHistory = [
    const TripRecord(
      routeLabel: 'San Luis → San Fernando',
      dayLabel: 'Yesterday',
      startTime: '6:55 AM',
      duration: '49 min',
    ),
    const TripRecord(
      routeLabel: 'San Fernando → San Luis',
      dayLabel: 'Yesterday',
      startTime: '5:20 PM',
      duration: '51 min',
    ),
  ];

  // ---- Issue reports ----
  final List<IssueReport> issueReports = [];

  void submitReport(String type, String description) {
    issueReports.insert(
      0,
      IssueReport(
        type: type,
        description: description,
        reportedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  // ---- Commuter-side integration ----
  // Publishes this driver's availability to the shared commuter [AppState]
  // so riders can see it, instead of maintaining a separate fleet model.
  AppState? _commuterState;

  void linkCommuterState(AppState appState) {
    _commuterState = appState;
    _publishStatus();
  }

  void _publishStatus() {
    _commuterState?.updateDriverStatus(
      DriverPublicStatus(
        status: availabilityStatus,
        vehicleName: vehicleName,
        plateNumber: plateNumber,
        routeLabel: selectedRoute?.label,
        capacity: vehicleCapacity,
      ),
    );
  }

  /// Removes this driver from commuter visibility, e.g. on logout.
  void goOffline() {
    acceptingPassengers = false;
    tripStatus = TripStatus.idle;
    tripStartTime = null;
    notifyListeners();
    _commuterState?.clearDriverStatus();
  }
}

/// Makes a single [DriverState] instance available to the driver module's
/// widget subtree, separate from the commuter [AppState].
class DriverStateScope extends InheritedNotifier<DriverState> {
  const DriverStateScope({
    super.key,
    required DriverState super.notifier,
    required super.child,
  });

  static DriverState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<DriverStateScope>();
    assert(scope != null, 'No DriverStateScope found in context');
    return scope!.notifier!;
  }
}
