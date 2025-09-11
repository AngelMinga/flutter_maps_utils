import 'dart:async';
import '../models/k_models.dart';

/// Clase para gestionar marcadores por categorías
class MarkerManager {
  /// Marcadores por categorías
  final Map<String, KMarker> _travelMarkers = {};
  final Map<String, KMarker> _vehicleMarkers = {};
  final Map<String, KMarker> _favoriteMarkers = {};
  final Map<String, KMarker> _trackingMarkers = {};

  /// Controlador de stream para notificar cambios en los marcadores
  final _markersController = StreamController<List<KMarker>>.broadcast();

  /// Stream para escuchar cambios en los marcadores
  Stream<List<KMarker>> get markersStream => _markersController.stream;

  /// Obtiene todos los marcadores
  List<KMarker> get allMarkers => [
        ..._travelMarkers.values,
        ..._vehicleMarkers.values,
        ..._favoriteMarkers.values,
        ..._trackingMarkers.values,
      ];

  /// Obtiene los marcadores de viajes
  List<KMarker> get travelMarkers => _travelMarkers.values.toList();

  /// Obtiene los marcadores de vehículos
  List<KMarker> get vehicleMarkers => _vehicleMarkers.values.toList();

  /// Obtiene los marcadores de favoritos
  List<KMarker> get favoriteMarkers => _favoriteMarkers.values.toList();

  /// Obtiene los marcadores de seguimiento
  List<KMarker> get trackingMarkers => _trackingMarkers.values.toList();

  /// Añade un marcador a la categoría de viajes
  void addTravelMarker(KMarker marker) {
    _travelMarkers[marker.id] = marker;
    _notifyMarkersUpdate();
  }

  /// Añade un marcador a la categoría de vehículos
  void addVehicleMarker(KMarker marker) {
    _vehicleMarkers[marker.id] = marker;
    _notifyMarkersUpdate();
  }

  /// Añade un marcador a la categoría de favoritos
  void addFavoriteMarker(KMarker marker) {
    _favoriteMarkers[marker.id] = marker;
    _notifyMarkersUpdate();
  }

  /// Añade un marcador a la categoría de seguimiento
  void addTrackingMarker(KMarker marker) {
    _trackingMarkers[marker.id] = marker;
    _notifyMarkersUpdate();
  }

  /// Actualiza un marcador existente
  void updateMarker(KMarker marker) {
    if (_travelMarkers.containsKey(marker.id)) {
      _travelMarkers[marker.id] = marker;
    } else if (_vehicleMarkers.containsKey(marker.id)) {
      _vehicleMarkers[marker.id] = marker;
    } else if (_favoriteMarkers.containsKey(marker.id)) {
      _favoriteMarkers[marker.id] = marker;
    } else if (_trackingMarkers.containsKey(marker.id)) {
      _trackingMarkers[marker.id] = marker;
    }
    _notifyMarkersUpdate();
  }

  /// Elimina un marcador por su ID
  void removeMarker(String markerId) {
    _travelMarkers.remove(markerId);
    _vehicleMarkers.remove(markerId);
    _favoriteMarkers.remove(markerId);
    _trackingMarkers.remove(markerId);
    _notifyMarkersUpdate();
  }

  /// Limpia todos los marcadores de la categoría de viajes
  void clearTravelMarkers() {
    _travelMarkers.clear();
    _notifyMarkersUpdate();
  }

  /// Limpia todos los marcadores de la categoría de vehículos
  void clearVehicleMarkers() {
    _vehicleMarkers.clear();
    _notifyMarkersUpdate();
  }

  /// Limpia todos los marcadores de la categoría de favoritos
  void clearFavoriteMarkers() {
    _favoriteMarkers.clear();
    _notifyMarkersUpdate();
  }

  /// Limpia todos los marcadores de la categoría de seguimiento
  void clearTrackingMarkers() {
    _trackingMarkers.clear();
    _notifyMarkersUpdate();
  }

  /// Limpia todos los marcadores
  void clearAllMarkers() {
    _travelMarkers.clear();
    _vehicleMarkers.clear();
    _favoriteMarkers.clear();
    _trackingMarkers.clear();
    _notifyMarkersUpdate();
  }

  /// Método para notificar cambios en los marcadores
  void _notifyMarkersUpdate() {
    _markersController.add(allMarkers);
  }

  /// Libera los recursos
  void dispose() {
    _markersController.close();
  }
}