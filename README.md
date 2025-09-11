# Maps Utils

Una librería de Flutter para trabajar con múltiples proveedores de mapas (Google Maps y Mapbox) a través de una interfaz común.

## Características

- Interfaz común para Google Maps y Mapbox
- Cambio dinámico entre proveedores de mapas en tiempo de ejecución
- Gestión de marcadores por categorías (viaje, vehículo, favoritos, seguimiento)
- Soporte para polilíneas, polígonos y círculos
- Eventos de cámara (movimiento, inactiva, tap, longPress)
- Estilos de mapa predefinidos y personalizados
- Animaciones de cámara
- Estados reactivos mediante Streams
- Preparado para futura integración con Huawei Map Kit

## Instalación

```yaml
dependencies:
  maps_utils:
    path: path/to/maps_utils
```

## Configuración

### Google Maps

1. Obtén una API Key de Google Maps en la [Google Cloud Console](https://console.cloud.google.com/)
2. Configura tu API Key en el archivo `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
  <application ...>
    <meta-data
      android:name="com.google.android.geo.API_KEY"
      android:value="TU_API_KEY"/>
  </application>
</manifest>
```

3. Para iOS, configura tu API Key en el archivo `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("TU_API_KEY")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### Mapbox

1. Obtén un token de acceso de Mapbox en [Mapbox](https://account.mapbox.com/)
2. Configura tu token en el archivo `android/app/src/main/res/values/strings.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Tu App</string>
    <string name="mapbox_access_token">TU_TOKEN_DE_ACCESO</string>
</resources>
```

3. Para iOS, configura tu token en el archivo `ios/Runner/Info.plist`:

```xml
<key>MGLMapboxAccessToken</key>
<string>TU_TOKEN_DE_ACCESO</string>
```

## Uso

### Inicialización

```dart
// Crear un controlador de mapas con Google Maps como proveedor inicial
MapControllerAdapter mapController = await MapControllerFactory.instance.createAdapter(
  provider: KMapProvider.google,
  initialCameraPosition: KCameraPosition(
    target: KLatLng(37.7749, -122.4194),
    zoom: 12,
  ),
);

// Construir el widget del mapa
Widget mapWidget = mapController.buildMapWidget();
```

### Cambiar entre proveedores

```dart
// Cambiar a Mapbox
KCameraPosition currentPosition = mapController.currentCameraPosition;
await mapController.dispose();

mapController = await MapControllerFactory.instance.createAdapter(
  provider: KMapProvider.mapbox,
  initialCameraPosition: currentPosition,
);
```

### Gestión de marcadores

```dart
// Añadir un marcador de viaje
mapController.addMarkerTravel(
  KMarker(
    id: 'travel_1',
    position: KLatLng(37.7749, -122.4194),
    title: 'San Francisco',
    snippet: 'Ciudad en California',
    icon: KBitmapDescriptor.defaultMarker,
  ),
);

// Añadir un marcador de vehículo
mapController.addMarkerVehicle(
  KMarker(
    id: 'vehicle_1',
    position: KLatLng(37.7849, -122.4294),
    title: 'Vehículo 1',
    snippet: 'En movimiento',
    icon: KBitmapDescriptor.defaultMarkerWithHue(KBitmapDescriptor.hueAzure),
  ),
);

// Limpiar marcadores de una categoría
mapController.clearMarkersTravel();
```

### Polilíneas, polígonos y círculos

```dart
// Añadir una polilínea
mapController.addPolyline(
  KPolyline(
    id: 'polyline_1',
    points: [
      KLatLng(37.7749, -122.4194),
      KLatLng(37.7849, -122.4294),
      KLatLng(37.7649, -122.4094),
    ],
    color: Colors.blue,
    width: 5,
  ),
);

// Añadir un polígono
mapController.addPolygon(
  KPolygon(
    id: 'polygon_1',
    points: [
      KLatLng(37.7649, -122.4094),
      KLatLng(37.7549, -122.3994),
      KLatLng(37.7649, -122.3894),
    ],
    fillColor: Colors.green.withOpacity(0.3),
    strokeColor: Colors.green,
    strokeWidth: 2,
  ),
);

// Añadir un círculo
mapController.addCircle(
  KCircle(
    id: 'circle_1',
    center: KLatLng(37.7549, -122.3994),
    radius: 500, // 500 metros
    fillColor: Colors.red.withOpacity(0.3),
    strokeColor: Colors.red,
    strokeWidth: 2,
  ),
);
```

### Eventos de cámara

```dart
// Escuchar movimientos de cámara
mapController.cameraMovementStream.listen((position) {
  print('Cámara movida a: ${position.target.latitude}, ${position.target.longitude}');
});

// Escuchar toques en el mapa
mapController.mapTapStream.listen((position) {
  print('Toque en el mapa en: ${position.latitude}, ${position.longitude}');
});
```

### Estilos de mapa

```dart
// Cambiar a estilo satélite
mapController.setMapStyle(KMapStyle.satellite);

// Cargar un estilo personalizado para Google Maps
mapController.setCustomMapStyle(jsonString); // Para Google Maps

// Cargar un estilo personalizado para Mapbox
mapController.setCustomMapStyle('mapbox://styles/username/style-id'); // Para Mapbox
```

### Animaciones de cámara

```dart
// Animar la cámara a una posición
mapController.animateCameraTo(
  KLatLng(37.7749, -122.4194),
  zoom: 15,
);

// Ajustar la cámara para mostrar un área
mapController.fitBounds(
  KLatLngBounds(
    southwest: KLatLng(37.7549, -122.4294),
    northeast: KLatLng(37.7849, -122.3994),
  ),
  padding: 50,
);
```

## Ejemplo completo

Consulta el archivo `lib/src/example/map_example.dart` para ver un ejemplo completo de uso de la librería.

## Licencia

Este proyecto está licenciado bajo la Licencia MIT - ver el archivo LICENSE para más detalles.


TODO: Include short and useful examples for package users. Add longer examples
to `/example` folder.

```dart
const like = 'sample';
```

## Additional information

TODO: Tell users more about the package: where to find more information, how to
contribute to the package, how to file issues, what response they can expect
from the package authors, and more.
