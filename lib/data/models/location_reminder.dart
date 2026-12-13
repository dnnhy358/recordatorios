import 'enums.dart';

/// Recordatorio por ubicacion (geocerca): al llegar o al salir de un lugar.
class LocationReminder {
  final String placeName;
  final double latitude;
  final double longitude;

  /// Radio de la geocerca en metros.
  final double radius;

  final LocationTrigger trigger;

  const LocationReminder({
    required this.placeName,
    required this.latitude,
    required this.longitude,
    this.radius = 200,
    this.trigger = LocationTrigger.arrive,
  });

  Map<String, dynamic> toMap() => {
        'placeName': placeName,
        'latitude': latitude,
        'longitude': longitude,
        'radius': radius,
        'trigger': trigger.index,
      };

  factory LocationReminder.fromMap(Map<String, dynamic> m) => LocationReminder(
        placeName: (m['placeName'] ?? '') as String,
        latitude: (m['latitude'] as num).toDouble(),
        longitude: (m['longitude'] as num).toDouble(),
        radius: ((m['radius'] ?? 200) as num).toDouble(),
        trigger: LocationTrigger.values[(m['trigger'] ?? 0) as int],
      );

  LocationReminder copyWith({
    String? placeName,
    double? latitude,
    double? longitude,
    double? radius,
    LocationTrigger? trigger,
  }) =>
      LocationReminder(
        placeName: placeName ?? this.placeName,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        radius: radius ?? this.radius,
        trigger: trigger ?? this.trigger,
      );
}
