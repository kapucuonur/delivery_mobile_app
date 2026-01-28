import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const CourierRouteApp());
}

class CourierRouteApp extends StatelessWidget {
  const CourierRouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Courier Route Optimizer',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const RouteScreen(),
    );
  }
}

class RouteScreen extends StatefulWidget {
  const RouteScreen({super.key});

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> {
  // Tampere coordinates
  static const LatLng _center = LatLng(61.4978, 23.7610);

  // Hardcoded list of 6 real delivery stops around Tampere (Valid addresses)
  final List<LatLng> _stops = [
    const LatLng(61.4980, 23.7610), // Central Square (Keskustori) - Depot
    const LatLng(61.4955, 23.7810), // Tampere Hall (Tampere-talo)
    const LatLng(61.4995, 23.7945), // Kaleva Church (Kalevan kirkko)
    const LatLng(61.4943, 23.7680), // Ratina Shopping Centre
    const LatLng(61.4965, 23.7350), // Pyynikki Observation Tower
    const LatLng(61.5030, 23.7800), // Tammela Stadium
  ];

  List<LatLng> _routePoints = [];

  Future<void> _fetchRoute() async {
    try {
      // 1. Get Optimized Stops from Local Python API
      final response = await http.get(Uri.parse('http://127.0.0.1:5001/optimize'));

      if (response.statusCode != 200) {
        throw Exception('Failed to load optimized route');
      }

      final List<dynamic> data = json.decode(response.body);
      final List<LatLng> optimizedStops = data
          .map((point) => LatLng(point['lat'] as double, point['lng'] as double))
          .toList();

      if (optimizedStops.isEmpty) return;

      // 2. Add Depot as the start point (if not already included by API logic, usually it is)
      // The API returns the full sorted list including start/end if the algorithm does so.
      // Based on our Python code: input_route = [depot] + stops. So it returns everything.

      // 3. Construct OSRM API URL
      // Format: {lon},{lat};{lon},{lat}...
      String coordinates = optimizedStops
          .map((p) => '${p.longitude},${p.latitude}')
          .join(';');
      
      final osrmUrl = Uri.parse(
          'https://router.project-osrm.org/route/v1/driving/$coordinates?overview=full&geometries=geojson');

      // 4. Get Road Path from OSRM
      final osrmResponse = await http.get(osrmUrl);

      if (osrmResponse.statusCode == 200) {
        final Map<String, dynamic> osrmData = json.decode(osrmResponse.body);
        final List<dynamic> routes = osrmData['routes'];

        if (routes.isNotEmpty) {
          final Map<String, dynamic> route = routes[0];
          final Map<String, dynamic> geometry = route['geometry'];
          final List<dynamic> coordinates = geometry['coordinates'];

          // GeoJSON returns [lon, lat], we need [lat, lon] for LatLng
          final List<LatLng> roadPoints = coordinates
              .map((coord) => LatLng(coord[1] as double, coord[0] as double))
              .toList();

           // Calculate distance in km
           double distanceKm = (route['distance'] as num) / 1000;

          setState(() {
            _routePoints = roadPoints;
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(
                content: Text('Route Optimized: ${distanceKm.toStringAsFixed(2)} km (by Road) 🚗'),
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      } else {
        throw Exception('Failed to fetch road path from OSRM');
      }

    } catch (e) {
      debugPrint('Error fetching route: $e');
       if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FlutterMap(
        options: MapOptions(
          initialCenter: _center,
          initialZoom: 13,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.delivery_mobile_app',
          ),
          PolylineLayer(
            polylines: [
              if (_routePoints.isNotEmpty)
                Polyline(
                  points: _routePoints,
                  color: Colors.blue,
                  strokeWidth: 4.0,
                ),
            ],
          ),
          MarkerLayer(
            markers: [
              for (int i = 0; i < _stops.length; i++)
                Marker(
                  point: _stops[i],
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.location_on,
                    color: i == 0 ? Colors.black : Colors.red,
                    size: 40,
                  ),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchRoute,
        child: const Icon(Icons.alt_route),
      ),
    );
  }
}
