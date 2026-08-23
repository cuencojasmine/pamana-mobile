import 'package:flutter/material.dart';

import '../state/app_state.dart';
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
              _availabilityCard(driverState),
              const SizedBox(height: 12),
              _vehicleCard(driverState),
              const SizedBox(height: 12),
              _routeCard(context, driverState),
              if (driverState.tripStatus == TripStatus.active) ...[
                const SizedBox(height: 12),
                _tripProgressCard(driverState),
              ],
              const SizedBox(height: 20),
              _primaryAction(context, driverState),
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

  Widget _availabilityCard(DriverState driverState) {
    final status = driverState.availabilityStatus;
    final isOnTrip = driverState.tripStatus == TripStatus.active;

    return _card(
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: status.color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Accepting Passengers',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                Text(
                  status.label.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: status.color,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: driverState.acceptingPassengers,
            activeThumbColor: const Color(0xFF0F382C),
            onChanged: isOnTrip
                ? null
                : (value) => driverState.setAcceptingPassengers(value),
          ),
        ],
      ),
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
                  'Plate: ${driverState.plateNumber} · Capacity: '
                  '${DriverState.vehicleCapacity} seats',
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
                const SizedBox(height: 2),
                Text(
                  driverState.tripStatus == TripStatus.active
                      ? 'Status: Active'
                      : 'Status: Not Started',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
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
              child: Text(
                driverState.selectedRoute == null ? 'Select' : 'Change',
              ),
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
          Row(
            children: [
              const Text(
                'Trip Progress',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const Spacer(),
              if (driverState.tripStartTime != null)
                Text(
                  'Started ${DriverState.formatTime(driverState.tripStartTime!)}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _progressStep(origin, done: true, isLast: false),
          _progressStep('Bacolor (next stop)',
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
    if (driverState.tripStatus == TripStatus.active) {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F382C),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => _handleEndTrip(context, driverState),
          child: const Text(
            'END TRIP',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    String? hint;
    if (!driverState.acceptingPassengers) {
      hint = 'Turn on “Accepting Passengers” to start a trip.';
    } else if (driverState.selectedRoute == null) {
      hint = 'Select a route to start a trip.';
    }

    return Column(
      children: [
        SizedBox(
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
            onPressed: driverState.canStartTrip ? driverState.startTrip : null,
            child: const Text(
              'START TRIP',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: 8),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ],
    );
  }

  Future<void> _handleEndTrip(
    BuildContext context,
    DriverState driverState,
  ) async {
    final durationText = driverState.tripStartTime == null
        ? '—'
        : '${DateTime.now().difference(driverState.tripStartTime!).inMinutes} min';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End this trip?'),
        content: Text('Travel time so far: $durationText'),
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
