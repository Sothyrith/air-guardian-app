class LocationContext {
  LocationContext({
    required this.latitude,
    required this.longitude,
    DateTime? capturedAt,
  }) : capturedAt = capturedAt ?? DateTime.now();

  final double latitude;
  final double longitude;
  final DateTime capturedAt;

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'capturedAt': capturedAt.toIso8601String(),
    };
  }

  factory LocationContext.fromMap(Map<String, dynamic> map) {
    return LocationContext(
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      capturedAt: DateTime.tryParse(map['capturedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
