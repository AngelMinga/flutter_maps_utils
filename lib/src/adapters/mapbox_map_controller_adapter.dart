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

  // Map to track annotations by their custom ID
  final Map<String, PointAnnotation> _markers = {};
  final Map<String, PolylineAnnotation> _polylines = {};
  final Map<String, PolygonAnnotation> _polygons = {};
  final Map<String, CircleAnnotation> _circles = {};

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
      'camera-changed',
      'map-idle',
      'map-tapped',
      'map-long-tapped',
    ]);
  }

  void _handleEvent(Event event) {
    final eventType = event.type;

    switch (eventType) {
      case 'camera-changed':
        _controller.getCameraState().then((cameraState) {
          final position = KCameraPosition(
            target: KLatLng(
              cameraState.center.coordinates.lat,
              cameraState.center.coordinates.lng,
            ),
            zoom: cameraState.zoom,
          );
          _cameraMoveController.add(position);
        });
        break;
      case 'map-idle':
        _cameraIdleController.add(null);
        break;
      case 'map-tapped':
      case 'map-long-tapped':
        final data = event.data as Map<String, dynamic>;
        final point = Point.fromJson(data['point']);
        final kLatLng = KLatLng(point.coordinates.lat, point.coordinates.lng);
        if (eventType == 'map-tapped') {
          _onTapController.add(kLatLng);
        } else {
          _onLongPressController.add(kLatLng);
        }
        break;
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
    /*if (marker.icon != null) {
      await _controller.images.addImage(marker.id, marker.icon!);
    }*/
    final options = PointAnnotationOptions(
      geometry: marker.position.toMapboxPosition(),
      image: marker.icon,
    );
    final annotation = await _pointManager.create(options);
    _markers[marker.id] = annotation;
  }

  @override
  Future<void> updateMarker(KMarker marker) async {
    // For simplicity, remove and add. A more optimized approach would be to use _pointManager.update().
    await removeMarker(marker.id);
    await addMarker(marker);
  }

  @override
  Future<void> removeMarker(String markerId) async {
    final annotation = _markers.remove(markerId);
    if (annotation != null) {
      await _pointManager.delete(annotation);
      /*if (annotation.iconImage != null) {
        await _controller.images.removeImage(annotation.iconImage!);
      }*/
    }
  }

  @override
  Future<void> clearAllMarkers() async {
    await _pointManager.deleteAll();
    /*for (final markerId in _markers.keys) {
      // Assuming imageId is the same as markerId
      await _controller.images.removeImage(markerId).catchError((_) {});
    }*/
    _markers.clear();
  }

  // --- Polilíneas ---
  @override
  Future<void> addPolyline(KPolyline polyline) async {
    final options = PolylineAnnotationOptions(
      geometry: LineString(
        coordinates: polyline.points.map((p) => p.toPosition()).toList(),
      ),
      lineColor: polyline.color,
      lineWidth: polyline.width,
    );
    final annotation = await _polylineManager.create(options);
    _polylines[polyline.id] = annotation;
  }

  @override
  Future<void> updatePolyline(KPolyline polyline) async {
    await removePolyline(polyline.id);
    await addPolyline(polyline);
  }

  @override
  Future<void> removePolyline(String polylineId) async {
    final annotation = _polylines.remove(polylineId);
    if (annotation != null) {
      await _polylineManager.delete(annotation);
    }
  }

  @override
  Future<void> clearPolylines() async => _polylineManager.deleteAll();

  // --- Polígonos ---
  @override
  Future<void> addPolygon(KPolygon polygon) async {
    final options = PolygonAnnotationOptions(
      geometry: Polygon(
        coordinates: [polygon.points.map((p) => p.toPosition()).toList()],
      ),
      fillColor: polygon.fillColor,
      fillOutlineColor: polygon.strokeColor,
    );
    final annotation = await _polygonManager.create(options);
    _polygons[polygon.id] = annotation;
  }

  @override
  Future<void> updatePolygon(KPolygon polygon) async {
    await removePolygon(polygon.id);
    await addPolygon(polygon);
  }

  @override
  Future<void> removePolygon(String polygonId) async {
    final annotation = _polygons.remove(polygonId);
    if (annotation != null) {
      await _polygonManager.delete(annotation);
    }
  }

  @override
  Future<void> clearPolygons() async => _polygonManager.deleteAll();

  // --- Círculos ---
  @override
  Future<void> addCircle(KCircle circle) async {
    final options = CircleAnnotationOptions(
      geometry: circle.center.toMapboxPosition(),
      circleRadius: circle.radius,
      circleColor: circle.fillColor,
      circleStrokeColor: circle.strokeColor,
      circleStrokeWidth: circle.strokeWidth,
    );
    final annotation = await _circleManager.create(options);
    _circles[circle.id] = annotation;
  }

  @override
  Future<void> updateCircle(KCircle circle) async {
    await removeCircle(circle.id);
    await addCircle(circle);
  }

  @override
  Future<void> removeCircle(String circleId) async {
    final annotation = _circles.remove(circleId);
    if (annotation != null) {
      await _circleManager.delete(annotation);
    }
  }

  @override
  Future<void> clearCircles() async => _circleManager.deleteAll();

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
      MbxEdgeInsets(
        top: padding,
        left: padding,
        bottom: padding,
        right: padding,
      ),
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
