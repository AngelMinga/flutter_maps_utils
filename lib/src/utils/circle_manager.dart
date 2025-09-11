import 'dart:async';
import '../models/k_models.dart';

/// Clase para gestionar círculos
class CircleManager {
  /// Mapa de círculos por ID
  final Map<String, KCircle> _circles = {};

  /// Controlador de stream para notificar cambios en los círculos
  final _circlesController = StreamController<List<KCircle>>.broadcast();

  /// Stream para escuchar cambios en los círculos
  Stream<List<KCircle>> get circlesStream => _circlesController.stream;

  /// Obtiene todos los círculos
  List<KCircle> get circles => _circles.values.toList();

  /// Añade un círculo
  void addCircle(KCircle circle) {
    _circles[circle.id] = circle;
    _notifyCirclesUpdate();
  }

  /// Actualiza un círculo existente
  void updateCircle(KCircle circle) {
    _circles[circle.id] = circle;
    _notifyCirclesUpdate();
  }

  /// Elimina un círculo por su ID
  void removeCircle(String circleId) {
    _circles.remove(circleId);
    _notifyCirclesUpdate();
  }

  /// Limpia todos los círculos
  void clearCircles() {
    _circles.clear();
    _notifyCirclesUpdate();
  }

  /// Método para notificar cambios en los círculos
  void _notifyCirclesUpdate() {
    _circlesController.add(circles);
  }

  /// Libera los recursos
  void dispose() {
    _circlesController.close();
  }
}