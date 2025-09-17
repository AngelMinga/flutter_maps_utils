import 'dart:async';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../controllers/map_controller_adapter.dart';
import '../models/k_models.dart';

class GoogleMapControllerAdapter extends MapControllerAdapter {
  final GoogleMapController _controller;
  final StreamController<KCameraPosition> _cameraMoveController = StreamController.broadcast();
  final StreamController<void> _cameraIdleController = StreamController.broadcast();

  GoogleMapControllerAdapter(this._controller);

  @override
  Stream<KCameraPosition> get onCameraMove => _cameraMoveController.stream;
  @override
  Stream<void> get onCameraIdle => _cameraIdleController.stream;
  // onTap y onLongPress se deben gestionar en el propio widget GoogleMap
  // y llamar a los streams correspondientes desde la UI.
  @override
  Stream<KLatLng> get onTap => throw UnimplementedError("Debes implementarlo en la UI");
  @override
  Stream<KLatLng> get onLongPress => throw UnimplementedError("Debes implementarlo en la UI");

  // --- Marcadores ---
  @override
  Future<void> addMarker(KMarker marker) async {
    final currentMarkers = markersNotifiers.value;
    currentMarkers[marker.id] = marker;
    markersNotifiers.value = Map.from(currentMarkers);
  }

  @override
  Future<void> updateMarker(KMarker marker) async {
     addMarker(marker); // En Google Maps, añadir reemplaza
  }

  @override
  Future<void> removeMarker(String markerId) async {
    final currentMarkers = markersNotifiers.value;
    currentMarkers.remove(markerId);
    markersNotifiers.value = Map.from(currentMarkers);
  }

  @override
  Future<void> clearAllMarkers() async {
    /*final currentMarkers = markersNotifiers.value;
    for (var key in currentMarkers.keys) {
      currentMarkers[key]?.clear();
    }
    markersNotifiers.value = Map.from(currentMarkers);*/
    markersNotifiers.value = {};
  }

  // --- Polilíneas ---
  @override
  Future<void> addPolyline(KPolyline polyline) async {
    final current = polylinesNotifier.value;
    current[polyline.id] = polyline;
    polylinesNotifier.value = Map.from(current);
  }

  @override
  Future<void> updatePolyline(KPolyline polyline) async {
    addPolyline(polyline);
  }

  @override
  Future<void> removePolyline(String polylineId) async {
    final current = polylinesNotifier.value;
    current.remove(polylineId);
    polylinesNotifier.value = Map.from(current);
  }

  @override
  Future<void> clearPolylines() async {
    polylinesNotifier.value = {};
  }

  // --- Polígonos ---
  @override
  Future<void> addPolygon(KPolygon polygon) async {
    final current = polygonsNotifier.value;
    current[polygon.id] = polygon;
    polygonsNotifier.value = Map.from(current);
  }

  @override
  Future<void> updatePolygon(KPolygon polygon) async {
    addPolygon(polygon);
  }

  @override
  Future<void> removePolygon(String polygonId) async {
    final current = polygonsNotifier.value;
    current.remove(polygonId);
    polygonsNotifier.value = Map.from(current);
  }

  @override
  Future<void> clearPolygons() async {
    polygonsNotifier.value = {};
  }

  // --- Círculos ---
  @override
  Future<void> addCircle(KCircle circle) async {
    final current = circlesNotifier.value;
    current[circle.id] = circle;
    circlesNotifier.value = Map.from(current);
  }

  @override
  Future<void> updateCircle(KCircle circle) async {
    addCircle(circle);
  }

  @override
  Future<void> removeCircle(String circleId) async {
    final current = circlesNotifier.value;
    current.remove(circleId);
    circlesNotifier.value = Map.from(current);
  }

  @override
  Future<void> clearCircles() async {
    circlesNotifier.value = {};
  }

  // --- Cámara ---
  @override
  void animateCameraTo(KLatLng target, double zoom) {
    _controller.animateCamera(CameraUpdate.newLatLngZoom(target.toGoogleLatLng(), zoom));
  }

  @override
  void fitBounds(KLatLngBounds bounds, {double padding = 50.0}) {
    _controller.animateCamera(CameraUpdate.newLatLngBounds(bounds.toGoogleLatLngBounds(), padding));
  }

  // --- Estilos ---
  @override
  Future<void> setMapStyle(KMapStyle style) async {
    String? jsonStyle;
    switch (style) {
      case KMapStyle.dark:
        jsonStyle = await rootBundle.loadString('assets/map_styles/google_dark.json');
        break;
      case KMapStyle.light:
         jsonStyle = await rootBundle.loadString('assets/map_styles/google_light.json');
        break;
      default:
        jsonStyle = null; // Estilo normal/satélite de Google
    }
    await _controller.setMapStyle(jsonStyle);
  }

  @override
  Future<void> setCustomMapStyle(String jsonStyle) async {
    await _controller.setMapStyle(jsonStyle);
  }

  @override
  void dispose() {
    _cameraMoveController.close();
    _cameraIdleController.close();
    markersNotifiers.dispose();
    polylinesNotifier.dispose();
    polygonsNotifier.dispose();
    circlesNotifier.dispose();
  }
}