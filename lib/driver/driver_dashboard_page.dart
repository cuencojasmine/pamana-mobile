import 'package:flutter/material.dart';

import '../state/driver_state.dart';
import 'driver_route_selection_page.dart';

class DriverDashboardPage extends StatelessWidget {
  const DriverDashboardPage({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final driverState = DriverStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Driver Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: ListenableBuilder(
        listenable: driverState,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text(
                '${_greeting()}, ${driverState.driverName.split(' ').first}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _vehicleCard(driverState),
              const SizedBox(height: 12),
              _routeCard(context, driverState),
              const SizedBox(height: 12),
              _statusCard(context, driverState),
              if (driverState.tripStatus == TripStatus.active) ...[
                const SizedBox(height: 12),
                _passengerCard(driverState),
                const SizedBox(height: 12),
                _vehicleStatusCard(driverState),
                const SizedBox(height: 12),
                _tripProgressCard(driverState),
              ],
              const SizedBox(height: 20),
              _primaryAction(context, driverState),
              if (driverState.dutyStatus == DutyStatus.onDuty &&
                  driverState.tripStatus == TripStatus.idle) ...[
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: driverState.endDuty,
                    child: const Text(
                      'End Duty',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _vehicleCard(DriverState driverState) {
    return _card(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8EFEA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.directions_bus_filled,
              color: Color(0xFF0F382C),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Vehicle',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
                Text(
                  driverState.vehicleName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  'Plate: ${driverState.plateNumber}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _routeCard(BuildContext context, DriverState driverState) {
    final canChange = driverState.tripStatus == TripStatus.idle;
    return _card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Route',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
                Text(
                  driverState.selectedRoute?.label ?? 'No route selected',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          if (canChange)
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DriverStateScope(
                    notifier: driverState,
                    child: const DriverRouteSelectionPage(),
                  ),
                ),
              ),
              child: const Text('Change'),
            ),
        ],
      ),
    );
  }

  Widget _statusCard(BuildContext context, DriverState driverState) {
    final isOnDuty = driverState.dutyStatus == DutyStatus.onDuty;
    final label = isOnDuty ? 'ON DUTY' : 'OFF DUTY';
    final color = isOnDuty ? Colors.green : Colors.grey;

    return _card(
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color == Colors.grey ? Colors.black87 : color,
            ),
          ),
          const Spacer(),
          if (driverState.tripStatus == TripStatus.active)
            const Row(
              children: [
                Icon(Icons.circle, size: 10, color: Colors.blue),
                SizedBox(width: 6),
                Text(
                  'Trip Active',
                  style: TextStyle(fontSize: 12, color: Colors.blue),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _passengerCard(DriverState driverState) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Passenger Load',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _stepButton(
                icon: Icons.remove,
                onPressed: driverState.passengerCount > 0
                    ? () => driverState.updatePassengerCount(-1)
                    : null,
              ),
              SizedBox(
                width: 100,
                child: Text(
                  '${driverState.passengerCount} / ${DriverState.vehicleCapacity}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _stepButton(
                icon: Icons.add,
                onPressed:
                    driverState.passengerCount < DriverState.vehicleCapacity
                        ? () => driverState.updatePassengerCount(1)
                        : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepButton(
      {required IconData icon, required VoidCallback? onPressed}) {
    return SizedBox(
      width: 44,
      height: 44,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
        ),
        onPressed: onPressed,
        child: Icon(icon),
      ),
    );
  }

  Widget _vehicleStatusCard(DriverState driverState) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.circle,
                size: 10,
                color: driverState.gpsTracking ? Colors.green : Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                driverState.gpsTracking ? 'GPS Tracking' : 'GPS Idle',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const Spacer(),
              Text(
                driverState.vehicleStatus.label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: driverState.vehicleStatus.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in VehicleOperationalStatus.values)
                ChoiceChip(
                  label:
                      Text(status.label, style: const TextStyle(fontSize: 11)),
                  selected: driverState.vehicleStatus == status,
                  onSelected: (_) => driverState.setVehicleStatus(status),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tripProgressCard(DriverState driverState) {
    final route = driverState.selectedRoute?.label ?? '';
    final parts = route.split('→').map((p) => p.trim()).toList();
    final origin = parts.isNotEmpty ? parts.first : 'Origin';
    final destination = parts.length > 1 ? parts.last : 'Destination';

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Trip Progress',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          _progressStep(origin, done: true, isLast: false),
          _progressStep('Bacolor (current)',
              done: false, isLast: false, isCurrent: true),
          _progressStep(destination, done: false, isLast: true),
        ],
      ),
    );
  }

  Widget _progressStep(
    String label, {
    required bool done,
    required bool isLast,
    bool isCurrent = false,
  }) {
    final color = done
        ? const Color(0xFF0F382C)
        : (isCurrent ? Colors.orange : Colors.grey.shade300);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.circle,
              size: done ? 18 : 12,
              color: color,
            ),
            if (!isLast)
              Container(width: 2, height: 28, color: Colors.grey.shade300),
          ],
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _primaryAction(BuildContext context, DriverState driverState) {
    String label;
    VoidCallback? onPressed;

    if (driverState.dutyStatus == DutyStatus.offDuty) {
      label = 'Start Duty';
      onPressed = () => _handleStartDuty(context, driverState);
    } else if (driverState.tripStatus == TripStatus.idle) {
      label = 'Start Trip';
      onPressed =
          driverState.selectedRoute != null ? driverState.startTrip : null;
    } else {
      label = 'End Trip';
      onPressed = () => _handleEndTrip(context, driverState);
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F382C),
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _handleStartDuty(
    BuildContext context,
    DriverState driverState,
  ) async {
    if (driverState.selectedRoute == null) {
      final choseRoute = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => DriverStateScope(
            notifier: driverState,
            child: const DriverRouteSelectionPage(),
          ),
        ),
      );
      if (choseRoute != true && driverState.selectedRoute == null) return;
    }

    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Start Duty?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _checkRow('Driver verified'),
            _checkRow('Vehicle: ${driverState.vehicleName}'),
            _checkRow('Route: ${driverState.selectedRoute?.label ?? '—'}'),
            _checkRow('GPS available'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Start Duty'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      driverState.startDuty();
    }
  }

  Widget _checkRow(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 16, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Future<void> _handleEndTrip(
    BuildContext context,
    DriverState driverState,
  ) async {
    final passengers = driverState.passengerCount;
    final durationText = driverState.tripStartTime == null
        ? '—'
        : '${DateTime.now().difference(driverState.tripStartTime!).inMinutes} min';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Trip Complete?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Passengers: $passengers'),
            Text('Travel time: $durationText'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('End Trip'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      driverState.endTrip();
    }
  }
}
