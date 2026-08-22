import 'package:flutter/material.dart';

import '../state/driver_state.dart';

class DriverTripHistoryPage extends StatelessWidget {
  const DriverTripHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final driverState = DriverStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trip History',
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
          if (driverState.tripHistory.isEmpty) {
            return Center(
              child: Text(
                'No trips recorded yet.',
                style: TextStyle(color: Colors.grey.shade500),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              for (final trip in driverState.tripHistory) _tripCard(trip),
            ],
          );
        },
      ),
    );
  }

  Widget _tripCard(TripRecord trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            trip.dayLabel,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            trip.routeLabel,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _statChip(Icons.schedule, trip.startTime),
              const SizedBox(width: 8),
              _statChip(Icons.timelapse, trip.duration),
              const SizedBox(width: 8),
              _statChip(Icons.groups_outlined, '${trip.passengers} pax'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EFEA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF0F382C)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F382C),
            ),
          ),
        ],
      ),
    );
  }
}
