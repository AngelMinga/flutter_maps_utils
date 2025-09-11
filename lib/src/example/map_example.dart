import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;

import '../controllers/map_controller_adapter.dart';
import '../controllers/map_controller_factory.dart';
import '../models/k_models.dart';

class MapExamplePage extends StatefulWidget {
  const MapExamplePage({super.key});

  @override
  State<MapExamplePage> createState() => _MapExamplePageState();
}

class _MapExamplePageState extends State<MapExamplePage> {
  MapControllerAdapter? _mapController;
  MapProvider _currentProvider = MapProvider.googleMaps;
  Uint8List? _markerIcon;

  final KLatLng _initialPosition = KLatLng(40.416775, -3.703790); // Madrid

  @override
  void initState() {
    super.initState();
    _loadMarkerIcon();
  }

  Future<void> _loadMarkerIcon() async {
    _markerIcon = await _getBytesFromAsset(
      'assets/images/custom_marker.png',
      100,
    );
  }

  Future<Uint8List> _getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: width,
    );
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(
      format: ui.ImageByteFormat.png,
    ))!.buffer.asUint8List();
  }

  void _onMapCreated(dynamic controller) {
    setState(() {
      _mapController = MapControllerFactory.create(
        _currentProvider,
        controller,
      );
      // Escuchar eventos de tap (ejemplo para Mapbox)
      _mapController?.onTap.listen((latLng) {
        print("Tap en: ${latLng.latitude}, ${latLng.longitude}");
      });
    });
  }

  void _switchMapProvider() {
    setState(() {
      _mapController?.dispose();
      _mapController = null;
      _currentProvider = _currentProvider == MapProvider.googleMaps
          ? MapProvider.mapbox
          : MapProvider.googleMaps;
    });
  }

  Widget _buildMapWidget() {
    if (_currentProvider == MapProvider.googleMaps) {
      return _buildGoogleMap();
    } else {
      return _buildMapboxMap();
    }
  }

  Widget _buildGoogleMap() {
    // El widget de Google necesita escuchar los notifiers para redibujar
    return ValueListenableBuilder(
      valueListenable: _mapController!.markersNotifiers,
      builder: (context, markers, child) {
        final allMarkers = markers.values
            .expand((map) => map.values)
            .map(
              (kMarker) => google.Marker(
                markerId: google.MarkerId(kMarker.id),
                position: kMarker.position.toGoogleLatLng(),
                icon: kMarker.icon != null
                    ? google.BitmapDescriptor.fromBytes(kMarker.icon!)
                    : google.BitmapDescriptor.defaultMarker,
                onTap: kMarker.onTap,
              ),
            )
            .toSet();

        return google.GoogleMap(
          initialCameraPosition: google.CameraPosition(
            target: _initialPosition.toGoogleLatLng(),
            zoom: 12,
          ),
          onMapCreated: _onMapCreated,
          markers: allMarkers,
          // Aquí se conectarían polylines, polygons, etc. de la misma manera
        );
      },
    );
  }

  Widget _buildMapboxMap() {
    return mapbox.MapWidget(
      key: ValueKey(_currentProvider.toString()),
      // Para forzar la reconstrucción
      onMapCreated: _onMapCreated,
      //resourceOptions: mapbox.ResourceOptions(accessToken: "YOUR_MAPBOX_ACCESS_TOKEN"), // Reemplazar
      cameraOptions: mapbox.CameraOptions(
        center: _initialPosition.toMapboxPosition().toJson(),
        zoom: 11.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa: ${_currentProvider.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_alt),
            onPressed: _switchMapProvider,
            tooltip: 'Cambiar Proveedor',
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_mapController == null) Center(child: _buildMapWidget()),
          if (_mapController != null) _buildMapWidget(),
          if (_mapController == null)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
      floatingActionButton: _mapController == null
          ? null
          : FloatingActionButton(
              onPressed: () {
                final marker = KMarker(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  position: _initialPosition,
                  icon: _markerIcon,
                  onTap: () => print("Marcador presionado!"),
                );
                _mapController!.addMarker(marker);
              },
              child: const Icon(Icons.add_location),
              tooltip: 'Añadir Marcador',
            ),
    );
  }
}
