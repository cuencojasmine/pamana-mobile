import 'package:flutter/material.dart';

import '../state/app_state.dart';

class NearbyStopsPage extends StatelessWidget {
  const NearbyStopsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nearby Stops',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => appState.setStopFilter(StopType.all),
            icon: const Icon(Icons.tune, size: 16, color: Colors.black),
            label: const Text(
              'Filter',
              style: TextStyle(color: Colors.black, fontSize: 12),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            if (appState.activeDriver != null) ...[
              _activeDriverCard(appState.activeDriver!),
              const SizedBox(height: 12),
            ],
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterPill(appState, 'All Stops', StopType.all),
                  _filterPill(appState, 'Jeepney', StopType.jeepney),
                  _filterPill(appState, 'Tricycle', StopType.tricycle),
                  _filterPill(appState, 'Terminal', StopType.terminal),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: appState.filteredStops.isEmpty
                  ? Center(
                      child: Text(
                        'No stops match this filter yet.',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    )
                  : ListView(
                      children: [
                        for (final stop in appState.filteredStops)
                          _stopItem(
                            title: stop.title,
                            distance: stop.distance,
                            badgeText: stop.badgeText,
                            badgeColor: stop.badgeColor,
                            nextArrival: stop.nextArrival,
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activeDriverCard(DriverPublicStatus driver) {
    final isAvailable = driver.status == DriverAvailabilityStatus.available;
    final isOnTrip = driver.status == DriverAvailabilityStatus.onTrip;
    if (!isAvailable && !isOnTrip) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: driver.status.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 10, color: driver.status.color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${driver.status.label} · ${driver.vehicleName}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (driver.routeLabel != null)
                  Text(
                    'Route: ${driver.routeLabel}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ),
          Text(
            '${driver.capacity} seats',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _filterPill(AppState appState, String label, StopType type) {
    final isSelected = appState.stopFilter == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        selected: isSelected,
        onSelected: (_) => appState.setStopFilter(type),
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFF0F382C),
        side: BorderSide(
          color: isSelected ? Colors.transparent : Colors.grey.shade300,
        ),
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _stopItem({
    required String title,
    required String distance,
    required String badgeText,
    required Color badgeColor,
    required String nextArrival,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.location_on, color: Color(0xFF0F382C)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  distance,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                nextArrival,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
