import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;

// Prefijo K para modelos comunes (agnósticos al proveedor)

/// Estilos de mapa predefinidos.
enum KMapStyle {
  normal,
  satellite,
  dark,
  light,
  custom
}

/// Representa una coordenada geográfica.
class KLatLng {
  final double latitude;
  final double longitude;

  KLatLng(this.latitude, this.longitude);

  google.LatLng toGoogleLatLng() => google.LatLng(latitude, longitude);

  /// Convierte un [LatLng] a un [mapbox.Position]
  mapbox.Position toPosition() => mapbox.Position(longitude, latitude);

  mapbox.Point toMapboxPosition() => mapbox.Point(coordinates: toPosition());
}

/// Representa los límites geográficos de un área.
class KLatLngBounds {
  final KLatLng southwest;
  final KLatLng northeast;

  KLatLngBounds({required this.southwest, required this.northeast});

  google.LatLngBounds toGoogleLatLngBounds() => google.LatLngBounds(
        southwest: southwest.toGoogleLatLng(),
        northeast: northeast.toGoogleLatLng(),
      );

  mapbox.CoordinateBounds toMapboxCoordinateBounds() => mapbox.CoordinateBounds(
        southwest: southwest.toMapboxPosition(),
        northeast: northeast.toMapboxPosition(),
    infiniteBounds: true,);
}

/// Representa la posición y zoom de la cámara.
class KCameraPosition {
  final KLatLng target;
  final double zoom;

  KCameraPosition({required this.target, required this.zoom});
}

/// Representa un marcador en el mapa.
class KMarker {
  final String id;
  final KLatLng position;
  final VoidCallback? onTap;
  final Uint8List? icon;

  KMarker({
    required this.id,
    required this.position,
    this.onTap,
    this.icon,
  });
}

/// Representa una polilínea (una ruta).
class KPolyline {
  final String id;
  final List<KLatLng> points;
  final int color;
  final double width;

  KPolyline({
    required this.id,
    required this.points,
    this.color = 0xFFFF0000, // Rojo por defecto
    this.width = 2.0,
  });
}

/// Representa un polígono (un área).
class KPolygon {
  final String id;
  final List<KLatLng> points;
  final int fillColor;
  final int strokeColor;
  final double strokeWidth;

  KPolygon({
    required this.id,
    required this.points,
    this.fillColor = 0x8A0000FF, // Azul semitransparente
    this.strokeColor = 0xFF0000FF, // Azul opaco
    this.strokeWidth = 2.0,
  });
}

/// Representa un círculo en el mapa.
class KCircle {
  final String id;
  final KLatLng center;
  final double radius; // en metros
  final int fillColor;
  final int strokeColor;
  final double strokeWidth;

  KCircle({
    required this.id,
    required this.center,
    required this.radius,
    this.fillColor = 0x8A00FF00, // Verde semitransparente
    this.strokeColor = 0xFF00FF00, // Verde opaco
    this.strokeWidth = 2.0,
  });
}