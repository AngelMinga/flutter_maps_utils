import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../controllers/map_controller_adapter.dart';
import '../models/k_models.dart';

class MapboxMapControllerAdapter extends MapControllerAdapter {
  final MapboxMap _controller;
  
  // Gestores de anotaciones de Mapbox
  late final PointAnnotationManager _pointManager;
  late final PolylineAnnotationManager _polylineManager;
  late final PolygonAnnotationManager _polygonManager;
  late final CircleAnnotationManager _circleManager;

  // Streams para eventos
  final StreamController<KCameraPosition> _cameraMoveController = StreamController.broadcast();
  final StreamController<void> _cameraIdleController = StreamController.broadcast();
  final StreamController<KLatLng> _onTapController = StreamController.broadcast();
  final StreamController<KLatLng> _onLongPressController = StreamController.broadcast();

  MapboxMapControllerAdapter(this._controller) {
    _controller.annotations.createPointAnnotationManager().then((value) => _pointManager = value);
    _controller.annotations.createPolylineAnnotationManager().then((value) => _polylineManager = value);
    _controller.annotations.createPolygonAnnotationManager().then((value) => _polygonManager = value);
    _controller.annotations.createCircleAnnotationManager().then((value) => _circleManager = value);

    // Suscripción a eventos del mapa
    _controller.subscribe(_handleEvent, [
      MapEvents.cameraChanged,
      MapEvents.mapIdle,
      MapEvents.mapTapped,
      MapEvents.mapLongTapped,
    ]);
  }

  void _handleEvent(Event event) {
    final eventType = event.type;
    final data = event.data as Map<String, dynamic>?;

    if (data == null) return;

    if (eventType == MapEvents.cameraChanged) {
      // Implementar si es necesario obtener la posición de la cámara en movimiento
    } else if (eventType == MapEvents.mapIdle) {
      _cameraIdleController.add(null);
    } else if (eventType == MapEvents.mapTapped) {
      final lat = data['point']['coordinates'][1];
      final lng = data['point']['coordinates'][0];
      _onTapController.add(KLatLng(lat, lng));
    } else if (eventType == MapEvents.mapLongTapped) {
      final lat = data['point']['coordinates'][1];
      final lng = data['point']['coordinates'][0];
      _onLongPressController.add(KLatLng(lat, lng));
    }
  }

  @override
  Stream<KCameraPosition> get onCameraMove => _cameraMoveController.stream;
  @override
  Stream<void> get onCameraIdle => _cameraIdleController.stream;
  @override
  Stream<KLatLng> get onTap => _onTapController.stream;
  @override
  Stream<KLatLng> get onLongPress => _onLongPressController.stream;

  // --- Marcadores ---
  @override
  Future<void> addMarker(KMarker marker) async {
    /* if (marker.icon != null) {
      await _controller.images.addImage(marker.id, marker.icon!);
    }*/
    final options = PointAnnotationOptions(
      geometry: marker.position.toMapboxPosition(),
      image: marker.icon,
    );
    _pointManager.create(options);
    // Aquí no se actualiza el notifier porque Mapbox gestiona su propio estado.
  }

  @override
  void updateMarker(KMarker marker) {
    // Mapbox no tiene un `update` directo, se elimina y se vuelve a crear.
    removeMarker(marker.id);
    addMarker(marker);
  }

  @override
  void removeMarker(String markerId) {
    // Se necesita encontrar la anotación para eliminarla. Esta parte es compleja
    // en Mapbox ya que el manager no devuelve las anotaciones por ID fácilmente.
    // Para una app real, se necesitaría un mapa local para rastrear `PointAnnotation`.
    print("Limpiando todos los marcadores en Mapbox para remover uno.");
    _pointManager.deleteAll();
  }

  @override
  void clearAllMarkers() {
    _pointManager.deleteAll();
  }

  // --- Polilíneas ---
  @override
  void addPolyline(KPolyline polyline) {
    final options = PolylineAnnotationOptions(
      geometry: LineString(
          coordinates: polyline.points.map((p) => p.toPosition()).toList()),
      //polyline.points.map((p) => p.toMapboxPosition()).toList(),
      lineColor: polyline.color,
      lineWidth: polyline.width,
    );
    _polylineManager.create(options);
  }

  @override
  void updatePolyline(KPolyline polyline) {
    clearPolylines();
    addPolyline(polyline);
  }

  @override
  void removePolyline(String polylineId) => clearPolylines();

  @override
  void clearPolylines() => _polylineManager.deleteAll();

  // --- Polígonos ---
  @override
  void addPolygon(KPolygon polygon) {
    final options = PolygonAnnotationOptions(
      geometry: Polygon(
          coordinates: [polygon.points.map((p) => p.toPosition()).toList()]),
      fillColor: polygon.fillColor,
      // lineColor: polygon.strokeColor,
    );
    _polygonManager.create(options);
  }

  @override
  void updatePolygon(KPolygon polygon) {
    clearPolygons();
    addPolygon(polygon);
  }

  @override
  void removePolygon(String polygonId) => clearPolygons();

  @override
  void clearPolygons() => _polygonManager.deleteAll();

  // --- Círculos ---
  @override
  void addCircle(KCircle circle) {
    final options = CircleAnnotationOptions(
      geometry: circle.center.toMapboxPosition(),
      circleRadius: circle.radius,
      circleColor: circle.fillColor,
      circleStrokeColor: circle.strokeColor,
      circleStrokeWidth: circle.strokeWidth,
    );
    _circleManager.create(options);
  }

  @override
  void updateCircle(KCircle circle) {
    clearCircles();
    addCircle(circle);
  }

  @override
  void removeCircle(String circleId) => clearCircles();

  @override
  void clearCircles() => _circleManager.deleteAll();

  // --- Cámara ---
  @override
  void animateCameraTo(KLatLng target, double zoom) {
    _controller.flyTo(
      CameraOptions(center: target.toMapboxPosition(), zoom: zoom),
      MapAnimationOptions(duration: 1000),
    );
  }

  @override
  void fitBounds(KLatLngBounds bounds, {double padding = 50.0}) async {
    final cameraOptions = await _controller.cameraForBounds(
      bounds.toMapboxCoordinateBounds(),
      MbxEdgeInsets(top: padding, left: padding, bottom: padding, right: padding),
    );
    _controller.flyTo(cameraOptions, MapAnimationOptions(duration: 1000));
  }

  // --- Estilos ---
  @override
  Future<void> setMapStyle(KMapStyle style) async {
    String styleUri;
    switch (style) {
      case KMapStyle.dark:
        styleUri = StyleURI.dark;
        break;
      case KMapStyle.light:
        styleUri = StyleURI.light;
        break;
      case KMapStyle.satellite:
        styleUri = StyleURI.satelliteStreets;
        break;
      default:
        styleUri = StyleURI.streets;
    }
    await _controller.style.setStyleURI(styleUri);
  }

  @override
  Future<void> setCustomMapStyle(String jsonStyle) async {
    await _controller.style.setStyleJSON(jsonStyle);
  }

  @override
  void dispose() {
    _controller.unsubscribe(_handleEvent);
    _cameraMoveController.close();
    _cameraIdleController.close();
    _onTapController.close();
    _onLongPressController.close();
  }
}