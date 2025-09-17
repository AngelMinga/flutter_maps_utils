import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/k_models.dart';

/// Interfaz abstracta para unificar el control de diferentes proveedores de mapas.
abstract class MapControllerAdapter {
  // Notificadores para el estado de los elementos del mapa
  final ValueNotifier<Map<String, KMarker>> markersNotifiers = ValueNotifier(
    {},
  );
  final ValueNotifier<Map<String, KPolyline>> polylinesNotifier = ValueNotifier(
    {},
  );
  final ValueNotifier<Map<String, KPolygon>> polygonsNotifier = ValueNotifier(
    {},
  );
  final ValueNotifier<Map<String, KCircle>> circlesNotifier = ValueNotifier({});

  // Streams para eventos del mapa
  Stream<KCameraPosition> get onCameraMove;

  Stream<void> get onCameraIdle;

  Stream<KLatLng> get onTap;

  Stream<KLatLng> get onLongPress;

  // --- Gestión de Marcadores ---
  Future<void> addMarker(KMarker marker);

  Future<void> updateMarker(KMarker marker);

  Future<void> removeMarker(String markerId);

  Future<void> clearAllMarkers();

  // --- Gestión de Polilíneas ---
  Future<void> addPolyline(KPolyline polyline);

  Future<void> updatePolyline(KPolyline polyline);

  Future<void> removePolyline(String polylineId);

  Future<void> clearPolylines();

  // --- Gestión de Polígonos ---
  Future<void> addPolygon(KPolygon polygon);

  Future<void> updatePolygon(KPolygon polygon);

  Future<void> removePolygon(String polygonId);

  Future<void> clearPolygons();

  // --- Gestión de Círculos ---
  Future<void> addCircle(KCircle circle);

  Future<void> updateCircle(KCircle circle);

  Future<void> removeCircle(String circleId);

  Future<void> clearCircles();

  // --- Control de Cámara ---
  void animateCameraTo(KLatLng target, double zoom);

  void fitBounds(KLatLngBounds bounds, {double padding});

  // --- Estilos de Mapa ---
  Future<void> setMapStyle(KMapStyle style);

  Future<void> setCustomMapStyle(String jsonStyle);

  // --- Limpieza ---
  void dispose();
}
