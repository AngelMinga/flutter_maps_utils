import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/map_controller_adapter.dart';
import '../models/k_models.dart';

/// Clase base abstracta para los adaptadores de mapas
abstract class BaseMapAdapter implements MapControllerAdapter {
  /// Marcadores por categorías
  final Map<String, KMarker> _markers = {};

  /// Polilíneas, polígonos y círculos
  final Map<String, KPolyline> _polylines = {};
  final Map<String, KPolygon> _polygons = {};
  final Map<String, KCircle> _circles = {};

  /// Controladores de streams
  final _markersController = StreamController<List<KMarker>>.broadcast();
  final _polylinesController = StreamController<List<KPolyline>>.broadcast();
  final _polygonsController = StreamController<List<KPolygon>>.broadcast();
  final _circlesController = StreamController<List<KCircle>>.broadcast();
  final _cameraPositionController =
      StreamController<KCameraPosition>.broadcast();

  /// Callbacks para eventos del mapa
  VoidCallback? _onCameraIdleCallback;
  void Function(KCameraPosition)? _onCameraMoveCallback;
  void Function(KLatLng)? _onMapTapCallback;
  void Function(KLatLng)? _onMapLongPressCallback;

  @override
  Stream<List<KMarker>> get markersStream => _markersController.stream;

  @override
  Stream<List<KPolyline>> get polylinesStream => _polylinesController.stream;

  @override
  Stream<List<KPolygon>> get polygonsStream => _polygonsController.stream;

  @override
  Stream<List<KCircle>> get circlesStream => _circlesController.stream;

  @override
  Stream<KCameraPosition> get cameraPositionStream =>
      _cameraPositionController.stream;

  @override
  void setOnCameraIdleCallback(VoidCallback callback) {
    _onCameraIdleCallback = callback;
  }

  @override
  void setOnCameraMoveCallback(
    void Function(KCameraPosition position) callback,
  ) {
    _onCameraMoveCallback = callback;
  }

  @override
  void setOnMapTapCallback(void Function(KLatLng position) callback) {
    _onMapTapCallback = callback;
  }

  @override
  void setOnMapLongPressCallback(void Function(KLatLng position) callback) {
    _onMapLongPressCallback = callback;
  }

  /// Método para notificar cambios en los marcadores
  void _notifyMarkersUpdate() {
    _markersController.add(_markers.values.toList());
  }

  /// Método para notificar cambios en las polilíneas
  void _notifyPolylinesUpdate() {
    _polylinesController.add(_polylines.values.toList());
  }

  /// Método para notificar cambios en los polígonos
  void _notifyPolygonsUpdate() {
    _polygonsController.add(_polygons.values.toList());
  }

  /// Método para notificar cambios en los círculos
  void _notifyCirclesUpdate() {
    _circlesController.add(_circles.values.toList());
  }

  /// Método para notificar cambios en la posición de la cámara
  void _notifyCameraPositionUpdate(KCameraPosition position) {
    _cameraPositionController.add(position);
    _onCameraMoveCallback?.call(position);
  }

  /// Método para notificar cuando la cámara está inactiva
  void _notifyCameraIdle() {
    _onCameraIdleCallback?.call();
  }

  /// Método para notificar cuando se toca el mapa
  void _notifyMapTap(KLatLng position) {
    _onMapTapCallback?.call(position);
  }

  /// Método para notificar cuando se mantiene presionado el mapa
  void _notifyMapLongPress(KLatLng position) {
    _onMapLongPressCallback?.call(position);
  }

  @override
  Future<void> addMarker(KMarker marker) async {
    _markers[marker.id] = marker;
    _notifyMarkersUpdate();
    await _updateMarkerOnMap(marker);
  }

  @override
  Future<void> updateMarker(KMarker marker) async {
    if (_markers.containsKey(marker.id)) {
      _markers[marker.id] = marker;
    }
    _notifyMarkersUpdate();
    await _updateMarkerOnMap(marker);
  }

  @override
  Future<void> removeMarker(String markerId) async {
    _markers.remove(markerId);
    _notifyMarkersUpdate();
    await _removeMarkerFromMap(markerId);
  }

  @override
  Future<void> clearMarkers() async {
    final markerIds = _markers.keys.toList();
    _markers.clear();
    _notifyMarkersUpdate();
    await _removeMarkersFromMap(markerIds);
  }

  @override
  Future<void> clearAllMarkers() async {
    final markerIds = [..._markers.keys];
    _markers.clear();
    _notifyMarkersUpdate();
    await _removeMarkersFromMap(markerIds);
  }

  @override
  Future<void> addPolyline(KPolyline polyline) async {
    _polylines[polyline.id] = polyline;
    _notifyPolylinesUpdate();
    await _updatePolylineOnMap(polyline);
  }

  @override
  Future<void> updatePolyline(KPolyline polyline) async {
    _polylines[polyline.id] = polyline;
    _notifyPolylinesUpdate();
    await _updatePolylineOnMap(polyline);
  }

  @override
  Future<void> removePolyline(String polylineId) async {
    _polylines.remove(polylineId);
    _notifyPolylinesUpdate();
    await _removePolylineFromMap(polylineId);
  }

  @override
  Future<void> clearPolylines() async {
    final polylineIds = _polylines.keys.toList();
    _polylines.clear();
    _notifyPolylinesUpdate();
    await _removePolylinesFromMap(polylineIds);
  }

  @override
  Future<void> addPolygon(KPolygon polygon) async {
    _polygons[polygon.id] = polygon;
    _notifyPolygonsUpdate();
    await _updatePolygonOnMap(polygon);
  }

  @override
  Future<void> updatePolygon(KPolygon polygon) async {
    _polygons[polygon.id] = polygon;
    _notifyPolygonsUpdate();
    await _updatePolygonOnMap(polygon);
  }

  @override
  Future<void> removePolygon(String polygonId) async {
    _polygons.remove(polygonId);
    _notifyPolygonsUpdate();
    await _removePolygonFromMap(polygonId);
  }

  @override
  Future<void> clearPolygons() async {
    final polygonIds = _polygons.keys.toList();
    _polygons.clear();
    _notifyPolygonsUpdate();
    await _removePolygonsFromMap(polygonIds);
  }

  @override
  Future<void> addCircle(KCircle circle) async {
    _circles[circle.id] = circle;
    _notifyCirclesUpdate();
    await _updateCircleOnMap(circle);
  }

  @override
  Future<void> updateCircle(KCircle circle) async {
    _circles[circle.id] = circle;
    _notifyCirclesUpdate();
    await _updateCircleOnMap(circle);
  }

  @override
  Future<void> removeCircle(String circleId) async {
    _circles.remove(circleId);
    _notifyCirclesUpdate();
    await _removeCircleFromMap(circleId);
  }

  @override
  Future<void> clearCircles() async {
    final circleIds = _circles.keys.toList();
    _circles.clear();
    _notifyCirclesUpdate();
    await _removeCirclesFromMap(circleIds);
  }

  @override
  Future<void> dispose() async {
    await _markersController.close();
    await _polylinesController.close();
    await _polygonsController.close();
    await _circlesController.close();
    await _cameraPositionController.close();
  }

  /// Métodos abstractos que deben ser implementados por las clases derivadas
  Future<void> _updateMarkerOnMap(KMarker marker);

  Future<void> _removeMarkerFromMap(String markerId);

  Future<void> _removeMarkersFromMap(List<String> markerIds);

  Future<void> _updatePolylineOnMap(KPolyline polyline);

  Future<void> _removePolylineFromMap(String polylineId);

  Future<void> _removePolylinesFromMap(List<String> polylineIds);

  Future<void> _updatePolygonOnMap(KPolygon polygon);

  Future<void> _removePolygonFromMap(String polygonId);

  Future<void> _removePolygonsFromMap(List<String> polygonIds);

  Future<void> _updateCircleOnMap(KCircle circle);

  Future<void> _removeCircleFromMap(String circleId);

  Future<void> _removeCirclesFromMap(List<String> circleIds);
}
