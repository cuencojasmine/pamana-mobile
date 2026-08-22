import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/jeepney_icon.dart';
import 'live_map_page.dart';

enum _RouteFilter { recommended, cheapest, fastest, fewestTransfers }

class _RouteOption {
  final String option;
  final String title;
  final String? tag;
  final int timeMinutes;
  final String eta;
  final int transfers;
  final double fare;
  final String waiting;
  final String availability;
  final Color availabilityColor;
  final String nextArrival;
  final String passengers;
  final String occupancyLabel;
  final Color occupancyColor;

  const _RouteOption({
    required this.option,
    required this.title,
    this.tag,
    required this.timeMinutes,
    required this.eta,
    required this.transfers,
    required this.fare,
    required this.waiting,
    required this.availability,
    required this.availabilityColor,
    required this.nextArrival,
    required this.passengers,
    required this.occupancyLabel,
    required this.occupancyColor,
  });
}

class AIRouteOptionsPage extends StatefulWidget {
  const AIRouteOptionsPage({super.key});

  @override
  State<AIRouteOptionsPage> createState() => _AIRouteOptionsPageState();
}

class _AIRouteOptionsPageState extends State<AIRouteOptionsPage> {
  _RouteFilter _selectedFilter = _RouteFilter.recommended;

  static const List<_RouteOption> _routeOptions = [
    _RouteOption(
      option: 'OPTION A',
      title: 'Most Reliable',
      tag: 'RECOMMENDED',
      timeMinutes: 52,
      eta: 'ETA 7:52 AM',
      transfers: 2,
      fare: 60.0,
      waiting: 'Est. waiting: 8–12 min',
      availability: 'High availability',
      availabilityColor: Colors.green,
      nextArrival: '7–11 min',
      passengers: '12 / 20',
      occupancyLabel: 'Moderate',
      occupancyColor: Colors.orange,
    ),
    _RouteOption(
      option: 'OPTION B',
      title: 'Cheapest',
      timeMinutes: 65,
      eta: 'ETA 8:05 AM',
      transfers: 2,
      fare: 50.0,
      waiting: 'Est. waiting: 12–18 min',
      availability: 'Medium availability',
      availabilityColor: Colors.orange,
      nextArrival: '12–18 min',
      passengers: '17 / 20',
      occupancyLabel: 'Near full',
      occupancyColor: Colors.red,
    ),
    _RouteOption(
      option: 'OPTION C',
      title: 'Fastest',
      timeMinutes: 45,
      eta: 'ETA 7:45 AM',
      transfers: 2,
      fare: 70.0,
      waiting: 'Est. waiting: 6–10 min',
      availability: 'High availability',
      availabilityColor: Colors.green,
      nextArrival: '6–10 min',
      passengers: '8 / 20',
      occupancyLabel: 'Comfortable',
      occupancyColor: Colors.green,
    ),
  ];

  List<_RouteOption> get _sortedOptions {
    final options = List<_RouteOption>.of(_routeOptions);
    switch (_selectedFilter) {
      case _RouteFilter.recommended:
        break;
      case _RouteFilter.cheapest:
        options.sort((a, b) => a.fare.compareTo(b.fare));
      case _RouteFilter.fastest:
        options.sort((a, b) => a.timeMinutes.compareTo(b.timeMinutes));
      case _RouteFilter.fewestTransfers:
        options.sort((a, b) => a.transfers.compareTo(b.transfers));
    }
    return options;
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AI Route Options',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: const [Icon(Icons.park_outlined), SizedBox(width: 16)],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'From: ${appState.tripFrom}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'To: ${appState.tripTo}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Time: ${appState.departureTime}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Edit',
                        style: TextStyle(fontSize: 12, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('Recommended', _RouteFilter.recommended),
                    _filterChip('Cheapest', _RouteFilter.cheapest),
                    _filterChip('Fastest', _RouteFilter.fastest),
                    _filterChip(
                        'Fewest Transfer', _RouteFilter.fewestTransfers),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final route in _sortedOptions) ...[
                _routeCard(context, route),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, _RouteFilter filter) {
    final isSelected = _selectedFilter == filter;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        selected: isSelected,
        onSelected: (_) => setState(() => _selectedFilter = filter),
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

  Widget _routeCard(BuildContext context, _RouteOption route) {
    final isRecommended = route.tag != null;
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LiveMapPage(
              fromLabel: AppStateScope.of(context).tripFrom,
              toLabel: AppStateScope.of(context).tripTo,
              routeTitle:
                  '${AppStateScope.of(context).tripFrom} – ${AppStateScope.of(context).tripTo}',
              viaLabel: 'Via Bacolor',
              nextArrival: route.nextArrival,
              availabilityLabel: route.availability,
              availabilityColor: route.availabilityColor,
              passengers: route.passengers,
              occupancyLabel: route.occupancyLabel,
              occupancyColor: route.occupancyColor,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isRecommended
              ? Border.all(color: const Color(0xFF0F382C), width: 1.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${route.option} • ${route.title}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
                if (route.tag != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F382C),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      route.tag!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.directions_walk, size: 18),
                Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                JeepneyIcon(size: 18),
                Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                JeepneyIcon(size: 18),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${route.timeMinutes} min',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${route.eta}  •  ${route.transfers} Transfers',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₱${route.fare.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      route.waiting,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.check_circle,
                    size: 14, color: route.availabilityColor),
                const SizedBox(width: 4),
                Text(
                  route.availability,
                  style: TextStyle(
                    fontSize: 11,
                    color: route.availabilityColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
