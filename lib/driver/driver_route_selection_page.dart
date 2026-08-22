import 'package:flutter/material.dart';

import '../state/driver_state.dart';

class DriverRouteSelectionPage extends StatelessWidget {
  const DriverRouteSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final driverState = DriverStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Assigned Routes',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListenableBuilder(
        listenable: driverState,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text(
                'Routes are assigned by your operator/cooperative. Select the '
                'one you are driving now.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 16),
              for (final route in driverState.assignedRoutes)
                _routeTile(
                  context,
                  driverState,
                  route,
                  isSelected: driverState.selectedRoute?.id == route.id,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _routeTile(
    BuildContext context,
    DriverState driverState,
    DriverRoute route, {
    required bool isSelected,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        driverState.selectRoute(route);
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: const Color(0xFF0F382C), width: 1.5)
              : Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.alt_route,
              color: isSelected ? const Color(0xFF0F382C) : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                route.label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFF0F382C)),
          ],
        ),
      ),
    );
  }
}
