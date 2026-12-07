import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/maps/routing_service.dart';
import '../../theme/app_theme.dart';

class MapsPanel extends StatefulWidget {
  const MapsPanel({super.key});

  @override
  State<MapsPanel> createState() => _MapsPanelState();
}

class _MapsPanelState extends State<MapsPanel> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  final LatLng _currentLocation = const LatLng(10.4806, -66.9036); // Default Caracas / Latin America center
  RouteResult? _currentRoute;
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Flutter Map View
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentLocation,
                initialZoom: 14.5,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.aveo.carui.aveo_car_ui',
                ),
                if (_currentRoute != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _currentRoute!.points,
                        strokeWidth: 5.0,
                        color: AppTheme.cyanAccent,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentLocation,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.navigation_rounded,
                        color: AppTheme.blueAccent,
                        size: 36,
                      ),
                    ),
                    if (_currentRoute != null && _currentRoute!.points.isNotEmpty)
                      Marker(
                        point: _currentRoute!.points.last,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: AppTheme.redCritical,
                          size: 36,
                        ),
                      ),
                  ],
                ),
              ],
            ),

            // Top Search Bar Floating Card
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Card(
                    color: AppTheme.surfaceDark.withValues(alpha: 0.92),
                    elevation: 6,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, color: AppTheme.cyanAccent),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                hintText: 'Buscar destino en mapa...',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onSubmitted: _performSearch,
                            ),
                          ),
                          if (_isSearching)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.cyanAccent),
                            )
                          else
                            IconButton(
                              icon: const Icon(Icons.arrow_forward_rounded, color: AppTheme.cyanAccent),
                              onPressed: () => _performSearch(_searchController.text),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Search Results Popup
                  if (_searchResults.isNotEmpty)
                    Card(
                      color: AppTheme.surfaceDark,
                      margin: const EdgeInsets.only(top: 6),
                      child: Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final place = _searchResults[index];
                            final String displayName = place['display_name'] ?? '';
                            return ListTile(
                              leading: const Icon(Icons.place_rounded, color: AppTheme.amberWarning),
                              title: Text(displayName, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
                              onTap: () => _selectDestination(place),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Route Details Card Banner (Bottom)
            if (_currentRoute != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 80,
                child: Card(
                  color: AppTheme.surfaceDark.withValues(alpha: 0.94),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.cyanAccent.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.alt_route_rounded, color: AppTheme.cyanAccent),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _currentRoute!.destinationName,
                                style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${_currentRoute!.distanceKm.toStringAsFixed(1)} km • ${_currentRoute!.durationMinutes.toStringAsFixed(0)} min estimados',
                                style: const TextStyle(color: AppTheme.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppTheme.textMuted),
                          onPressed: () {
                            setState(() {
                              _currentRoute = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Map Controls (Zoom In/Out / Recenter)
            Positioned(
              bottom: 16,
              right: 16,
              child: Column(
                children: [
                  FloatingActionButton.small(
                    heroTag: 'zoomIn',
                    backgroundColor: AppTheme.surfaceDark,
                    child: const Icon(Icons.add_rounded, color: AppTheme.cyanAccent),
                    onPressed: () {
                      _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1);
                    },
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'zoomOut',
                    backgroundColor: AppTheme.surfaceDark,
                    child: const Icon(Icons.remove_rounded, color: AppTheme.cyanAccent),
                    onPressed: () {
                      _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _performSearch(String query) async {
    if (query.trim().isEmpty) return;
    setState(() {
      _isSearching = true;
      _searchResults = [];
    });
    final results = await RoutingService.searchPlaces(query);
    setState(() {
      _isSearching = false;
      _searchResults = results;
    });
  }

  void _selectDestination(Map<String, dynamic> place) async {
    final lat = double.parse(place['lat'].toString());
    final lon = double.parse(place['lon'].toString());
    final dest = LatLng(lat, lon);
    final String name = place['display_name'] ?? 'Destino';

    setState(() {
      _searchResults = [];
      _isSearching = true;
    });

    final route = await RoutingService.getRoute(_currentLocation, dest, name);
    setState(() {
      _isSearching = false;
      _currentRoute = route;
    });

    if (route != null) {
      _mapController.move(dest, 14);
    }
  }
}
