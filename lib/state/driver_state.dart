import 'package:flutter/material.dart';

enum DutyStatus { offDuty, onDuty }

enum TripStatus { idle, active }

enum VehicleOperationalStatus {
  available,
  moving,
  stopped,
  atTerminal,
  full,
  outOfService,
}

extension VehicleOperationalStatusLabel on VehicleOperationalStatus {
  String get label => switch (this) {
        VehicleOperationalStatus.available => 'Available',
        VehicleOperationalStatus.moving => 'Moving',
        VehicleOperationalStatus.stopped => 'Stopped',
        VehicleOperationalStatus.atTerminal => 'At Terminal',
        VehicleOperationalStatus.full => 'Full',
        VehicleOperationalStatus.outOfService => 'Out of Service',
      };

  Color get color => switch (this) {
        VehicleOperationalStatus.available => Colors.green,
        VehicleOperationalStatus.moving => Colors.green,
        VehicleOperationalStatus.stopped => Colors.orange,
        VehicleOperationalStatus.atTerminal => const Color(0xFF0F382C),
        VehicleOperationalStatus.full => Colors.red,
        VehicleOperationalStatus.outOfService => Colors.grey,
      };
}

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
  final int passengers;

  const TripRecord({
    required this.routeLabel,
    required this.dayLabel,
    required this.startTime,
    required this.duration,
    required this.passengers,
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
/// a backend yet — GPS/passenger/status values here are placeholders for
/// the later realtime phase (Supabase), not real device data.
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
  }

  // ---- Duty / trip ----
  DutyStatus dutyStatus = DutyStatus.offDuty;
  TripStatus tripStatus = TripStatus.idle;
  DateTime? tripStartTime;
  int passengerCount = 0;
  static const int vehicleCapacity = 20;
  VehicleOperationalStatus vehicleStatus = VehicleOperationalStatus.available;
  bool gpsTracking = false;

  bool get canStartDuty =>
      selectedRoute != null && dutyStatus == DutyStatus.offDuty;

  void startDuty() {
    dutyStatus = DutyStatus.onDuty;
    notifyListeners();
  }

  void endDuty() {
    dutyStatus = DutyStatus.offDuty;
    tripStatus = TripStatus.idle;
    gpsTracking = false;
    vehicleStatus = VehicleOperationalStatus.available;
    notifyListeners();
  }

  void startTrip() {
    tripStatus = TripStatus.active;
    tripStartTime = DateTime.now();
    passengerCount = 0;
    gpsTracking = true;
    vehicleStatus = VehicleOperationalStatus.moving;
    notifyListeners();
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
      startTime: _formatTime(start),
      duration: '$minutes min',
      passengers: passengerCount,
    );
    tripHistory.insert(0, record);

    tripStatus = TripStatus.idle;
    tripStartTime = null;
    gpsTracking = false;
    vehicleStatus = VehicleOperationalStatus.available;
    notifyListeners();
    return record;
  }

  static String _formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  void updatePassengerCount(int delta) {
    passengerCount = (passengerCount + delta).clamp(0, vehicleCapacity);
    if (passengerCount >= vehicleCapacity &&
        vehicleStatus != VehicleOperationalStatus.outOfService) {
      vehicleStatus = VehicleOperationalStatus.full;
    } else if (vehicleStatus == VehicleOperationalStatus.full &&
        passengerCount < vehicleCapacity) {
      vehicleStatus = VehicleOperationalStatus.moving;
    }
    notifyListeners();
  }

  void setVehicleStatus(VehicleOperationalStatus status) {
    vehicleStatus = status;
    notifyListeners();
  }

  // ---- Trip history (sample data) ----
  final List<TripRecord> tripHistory = [
    const TripRecord(
      routeLabel: 'San Luis → San Fernando',
      dayLabel: 'Yesterday',
      startTime: '6:55 AM',
      duration: '49 min',
      passengers: 16,
    ),
    const TripRecord(
      routeLabel: 'San Fernando → San Luis',
      dayLabel: 'Yesterday',
      startTime: '5:20 PM',
      duration: '51 min',
      passengers: 14,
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
