
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import '../adapters/google_map_controller_adapter.dart';
import '../adapters/mapbox_map_controller_adapter.dart';
import 'map_controller_adapter.dart';

/// Enum para definir el proveedor de mapas.
enum MapProvider {
  googleMaps,
  mapbox,
  huawei, // Listo para el futuro
}

class MapControllerFactory {
  /// Crea y devuelve el adaptador de controlador de mapa apropiado.
  static MapControllerAdapter create(MapProvider provider, dynamic controller) {
    switch (provider) {
      case MapProvider.googleMaps:
        if (controller is GoogleMapController) {
          return GoogleMapControllerAdapter(controller);
        }
        throw ArgumentError('Se esperaba un GoogleMapController para MapProvider.googleMaps');
      case MapProvider.mapbox:
        if (controller is MapboxMap) {
          return MapboxMapControllerAdapter(controller);
        }
        throw ArgumentError('Se esperaba un MapboxMapController para MapProvider.mapbox');
      case MapProvider.huawei:
        // Aquí se instanciaría el futuro HuaweiMapControllerAdapter
        throw UnimplementedError('El adaptador de Huawei Maps aún no está implementado.');
      default:
        throw Exception('Proveedor de mapas no soportado: $provider');
    }
  }
}
