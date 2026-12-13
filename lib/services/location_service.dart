import 'dart:async';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../core/utils.dart';
import '../data/models/enums.dart';
import '../data/models/location_reminder.dart';
import '../data/models/reminder.dart';
import '../data/models/task_list.dart';
import 'notification_service.dart';

/// Resultado de una busqueda/nominacion de lugar.
class PlaceResult {
  final String name;
  final double latitude;
  final double longitude;
  PlaceResult(this.name, this.latitude, this.longitude);
}

/// Servicio de ubicacion y geocercas (recordatorios al llegar/salir).
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  StreamSubscription<Position>? _subscription;
  List<Reminder> _reminders = [];
  List<TaskList> _lists = [];
  final Map<int, bool> _inside = {};

  Future<bool> ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return false;
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<Position?> currentPosition() async {
    if (!await ensurePermission()) return null;
    return Geolocator.getCurrentPosition();
  }

  Future<List<PlaceResult>> searchPlaces(String query) async {
    final results = await locationFromAddress(query);
    final out = <PlaceResult>[];
    for (final loc in results.take(6)) {
      String label = query;
      try {
        final marks = await placemarkFromCoordinates(loc.latitude, loc.longitude);
        if (marks.isNotEmpty) {
          final m = marks.first;
          label = [m.name, m.locality, m.country]
              .where((e) => e != null && e.isNotEmpty)
              .join(', ');
        }
      } catch (_) {}
      out.add(PlaceResult(label, loc.latitude, loc.longitude));
    }
    return out;
  }

  Future<String> describeLocation(double lat, double lng) async {
    try {
      final marks = await placemarkFromCoordinates(lat, lng);
      if (marks.isNotEmpty) {
        final m = marks.first;
        return [m.name, m.locality, m.country]
            .where((e) => e != null && e.isNotEmpty)
            .join(', ');
      }
    } catch (_) {}
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  /// Comienza a vigilar las geocercas de los recordatorios activos.
  void startMonitoring(List<Reminder> reminders, List<TaskList> lists) {
    _reminders = reminders.where((r) => r.location != null && !r.isCompleted).toList();
    _lists = lists;
    _subscription?.cancel();
    if (_reminders.isEmpty) return;

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 50,
    );
    _subscription = Geolocator.getPositionStream(locationSettings: settings)
        .listen(_onPosition);
  }

  Future<void> _onPosition(Position position) async {
    for (final r in _reminders) {
      final geo = r.location!;
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        geo.latitude,
        geo.longitude,
      );
      final isInside = distance <= geo.radius;
      final wasInside = _inside[r.id] ?? false;

      if (geo.trigger == LocationTrigger.arrive && isInside && !wasInside) {
        await _fire(r);
      } else if (geo.trigger == LocationTrigger.leave && !isInside && wasInside) {
        await _fire(r);
      }
      _inside[r.id ?? 0] = isInside;
    }
  }

  Future<void> _fire(Reminder r) async {
    final list = _lists.firstOrNullWhere((l) => l.id == r.listId);
    await NotificationService.instance.showNow(
      id: (r.id ?? 0) + 700000,
      title: r.title,
      body: 'Cerca de: ${r.location?.placeName ?? ''}',
      list: list,
    );
  }

  void stopMonitoring() {
    _subscription?.cancel();
    _subscription = null;
  }
}
