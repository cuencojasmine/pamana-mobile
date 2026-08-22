class HazardZone {
  final String id;
  final String title;
  final double latitude;
  final double longitude;
  final double radiusMeters;

  HazardZone({
    required this.id,
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
  });

  /// Convenience getter for center as a coordinate pair.
  // Note: conversion to map-specific LatLng should be done by the UI-layer.
  Map<String, double> get center => {'lat': latitude, 'lng': longitude};
}
