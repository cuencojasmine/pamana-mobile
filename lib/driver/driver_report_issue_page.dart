import 'package:flutter/material.dart';

import '../state/driver_state.dart';

class DriverReportIssuePage extends StatefulWidget {
  const DriverReportIssuePage({super.key});

  @override
  State<DriverReportIssuePage> createState() => _DriverReportIssuePageState();
}

class _DriverReportIssuePageState extends State<DriverReportIssuePage> {
  static const _issueTypes = [
    'Vehicle problem',
    'Road obstruction',
    'Heavy traffic',
    'Accident',
    'Other',
  ];

  String _selectedType = _issueTypes.first;
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    final driverState = DriverStateScope.of(context);
    driverState.submitReport(_selectedType, _descriptionController.text.trim());
    _descriptionController.clear();
    setState(() => _selectedType = _issueTypes.first);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report submitted to your operator/LGU.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report an Issue',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Container(
            padding: const EdgeInsets.all(8),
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
            child: RadioGroup<String>(
              groupValue: _selectedType,
              onChanged: (value) => setState(() => _selectedType = value!),
              child: Column(
                children: [
                  for (final type in _issueTypes)
                    RadioListTile<String>(
                      value: type,
                      title: Text(type, style: const TextStyle(fontSize: 14)),
                      activeColor: const Color(0xFF0F382C),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Description',
              alignLabelWithHint: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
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
              onPressed: _submit,
              child: const Text(
                'Submit Report',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
