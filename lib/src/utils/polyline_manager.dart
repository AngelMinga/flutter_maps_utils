import 'dart:async';
import '../models/k_models.dart';

/// Clase para gestionar polilíneas
class PolylineManager {
  /// Mapa de polilíneas por ID
  final Map<String, KPolyline> _polylines = {};

  /// Controlador de stream para notificar cambios en las polilíneas
  final _polylinesController = StreamController<List<KPolyline>>.broadcast();

  /// Stream para escuchar cambios en las polilíneas
  Stream<List<KPolyline>> get polylinesStream => _polylinesController.stream;

  /// Obtiene todas las polilíneas
  List<KPolyline> get polylines => _polylines.values.toList();

  /// Añade una polilínea
  void addPolyline(KPolyline polyline) {
    _polylines[polyline.id] = polyline;
    _notifyPolylinesUpdate();
  }

  /// Actualiza una polilínea existente
  void updatePolyline(KPolyline polyline) {
    _polylines[polyline.id] = polyline;
    _notifyPolylinesUpdate();
  }

  /// Elimina una polilínea por su ID
  void removePolyline(String polylineId) {
    _polylines.remove(polylineId);
    _notifyPolylinesUpdate();
  }

  /// Limpia todas las polilíneas
  void clearPolylines() {
    _polylines.clear();
    _notifyPolylinesUpdate();
  }

  /// Método para notificar cambios en las polilíneas
  void _notifyPolylinesUpdate() {
    _polylinesController.add(polylines);
  }

  /// Libera los recursos
  void dispose() {
    _polylinesController.close();
  }
}