import 'dart:async';
import '../models/k_models.dart';

/// Clase para gestionar eventos y animaciones de cámara
class CameraManager {
  /// Controlador de stream para notificar movimientos de cámara
  final _cameraMovementController = StreamController<KCameraPosition>.broadcast();

  /// Controlador de stream para notificar cuando la cámara está inactiva
  final _cameraIdleController = StreamController<void>.broadcast();

  /// Controlador de stream para notificar toques en el mapa
  final _mapTapController = StreamController<KLatLng>.broadcast();

  /// Controlador de stream para notificar toques largos en el mapa
  final _mapLongPressController = StreamController<KLatLng>.broadcast();

  /// Stream para escuchar movimientos de cámara
  Stream<KCameraPosition> get cameraMovementStream => _cameraMovementController.stream;

  /// Stream para escuchar cuando la cámara está inactiva
  Stream<void> get cameraIdleStream => _cameraIdleController.stream;

  /// Stream para escuchar toques en el mapa
  Stream<KLatLng> get mapTapStream => _mapTapController.stream;

  /// Stream para escuchar toques largos en el mapa
  Stream<KLatLng> get mapLongPressStream => _mapLongPressController.stream;

  /// Posición actual de la cámara
  KCameraPosition _currentCameraPosition = KCameraPosition(
    target: KLatLng(0, 0),
    zoom: 10,
   /* tilt: 0,
    bearing: 0,*/
  );

  /// Obtiene la posición actual de la cámara
  KCameraPosition get currentCameraPosition => _currentCameraPosition;

  /// Notifica un movimiento de cámara
  void notifyCameraMovement(KCameraPosition position) {
    _currentCameraPosition = position;
    _cameraMovementController.add(position);
  }

  /// Notifica que la cámara está inactiva
  void notifyCameraIdle() {
    _cameraIdleController.add(null);
  }

  /// Notifica un toque en el mapa
  void notifyMapTap(KLatLng position) {
    _mapTapController.add(position);
  }

  /// Notifica un toque largo en el mapa
  void notifyMapLongPress(KLatLng position) {
    _mapLongPressController.add(position);
  }

  /// Libera los recursos
  void dispose() {
    _cameraMovementController.close();
    _cameraIdleController.close();
    _mapTapController.close();
    _mapLongPressController.close();
  }
}