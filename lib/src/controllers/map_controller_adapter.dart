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
  void addMarker(KMarker marker);

  void updateMarker(KMarker marker);

  void removeMarker(String markerId);

  void clearAllMarkers();

  // --- Gestión de Polilíneas ---
  void addPolyline(KPolyline polyline);

  void updatePolyline(KPolyline polyline);

  void removePolyline(String polylineId);

  void clearPolylines();

  // --- Gestión de Polígonos ---
  void addPolygon(KPolygon polygon);

  void updatePolygon(KPolygon polygon);

  void removePolygon(String polygonId);

  void clearPolygons();

  // --- Gestión de Círculos ---
  void addCircle(KCircle circle);

  void updateCircle(KCircle circle);

  void removeCircle(String circleId);

  void clearCircles();

  // --- Control de Cámara ---
  void animateCameraTo(KLatLng target, double zoom);

  void fitBounds(KLatLngBounds bounds, {double padding});

  // --- Estilos de Mapa ---
  Future<void> setMapStyle(KMapStyle style);

  Future<void> setCustomMapStyle(String jsonStyle);

  // --- Limpieza ---
  void dispose();
}
