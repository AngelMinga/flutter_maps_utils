import 'dart:async';
import '../models/k_models.dart';

/// Clase para gestionar polígonos
class PolygonManager {
  /// Mapa de polígonos por ID
  final Map<String, KPolygon> _polygons = {};

  /// Controlador de stream para notificar cambios en los polígonos
  final _polygonsController = StreamController<List<KPolygon>>.broadcast();

  /// Stream para escuchar cambios en los polígonos
  Stream<List<KPolygon>> get polygonsStream => _polygonsController.stream;

  /// Obtiene todos los polígonos
  List<KPolygon> get polygons => _polygons.values.toList();

  /// Añade un polígono
  void addPolygon(KPolygon polygon) {
    _polygons[polygon.id] = polygon;
    _notifyPolygonsUpdate();
  }

  /// Actualiza un polígono existente
  void updatePolygon(KPolygon polygon) {
    _polygons[polygon.id] = polygon;
    _notifyPolygonsUpdate();
  }

  /// Elimina un polígono por su ID
  void removePolygon(String polygonId) {
    _polygons.remove(polygonId);
    _notifyPolygonsUpdate();
  }

  /// Limpia todos los polígonos
  void clearPolygons() {
    _polygons.clear();
    _notifyPolygonsUpdate();
  }

  /// Método para notificar cambios en los polígonos
  void _notifyPolygonsUpdate() {
    _polygonsController.add(polygons);
  }

  /// Libera los recursos
  void dispose() {
    _polygonsController.close();
  }
}