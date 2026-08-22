import 'package:flutter/material.dart';

import '../widgets/jeepney_icon.dart';

class TripDetailsPage extends StatelessWidget {
  const TripDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trip Details',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0F382C),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'On the way',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Have a safe trip!',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'San Luis → San Fernando',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Text(
              'via Bacolor',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 24),
            _timelineStep(
              icon: const Icon(Icons.directions_walk,
                  size: 16, color: Color(0xFF0F382C)),
              title: 'Walk to San Luis Public Market',
              subtitle: '3 min (200 m)',
            ),
            _timelineStep(
              icon: const Icon(Icons.electric_rickshaw,
                  size: 16, color: Color(0xFF0F382C)),
              title: 'Ride Tricycle',
              subtitle: 'San Luis Public Market Terminal\nEst. 5 min',
              price: '₱15.00',
            ),
            _timelineStep(
              icon: const JeepneyIcon(size: 16, color: Color(0xFF0F382C)),
              title: 'Ride Jeepney (San Luis – Bacolor)',
              subtitle: 'Est. 20 min',
              price: '₱20.00',
            ),
            _timelineStep(
              icon: const Icon(Icons.transfer_within_a_station,
                  size: 16, color: Color(0xFF0F382C)),
              title: 'Transfer at Bacolor Terminal',
              subtitle: 'Est. wait: 5–10 min',
            ),
            _timelineStep(
              icon: const JeepneyIcon(size: 16, color: Color(0xFF0F382C)),
              title: 'Ride Jeepney (Bacolor – San Fernando)',
              subtitle: 'Est. 15 min',
              price: '₱25.00',
            ),
            _timelineStep(
              icon: const Icon(Icons.location_on,
                  size: 16, color: Color(0xFF0F382C)),
              title: 'Arrive at San Fernando Terminal',
              subtitle: '7:52 AM (Est.)',
              isLast: true,
            ),
            const Divider(height: 40),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Fare (Est.)',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                Text(
                  '₱60.00',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Travel Time',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                Text(
                  '52 min',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _timelineStep({
    required Widget icon,
    required String title,
    required String subtitle,
    String? price,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: const Color(0xFFE8EFEA),
              child: icon,
            ),
            if (!isLast)
              Container(width: 2, height: 45, color: Colors.grey.shade300),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                        subtitle,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (price != null)
                  Text(
                    price,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
