import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:ui' as ui; // For ImageFilter
import 'package:dio/dio.dart';
import 'package:aeris_aether/core/services/analytics_service.dart';
import 'package:aeris_aether/core/services/user_service.dart';
import 'package:aeris_aether/core/services/ad_service.dart';
import 'package:aeris_aether/injection_container.dart';
import 'package:geolocator/geolocator.dart';
import '../widgets/fade_in_slide.dart';
import 'search_location_page.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  LatLng _selectedLocation = const LatLng(20.5937, 78.9629); // Default to India
  String _selectedCity = "Tap on map to select";
  bool _isReversing = false;
  LatLng? _currentLocation;
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    sl<AdService>().loadInterstitialAd();
    _fetchCurrentLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        final position = await Geolocator.getCurrentPosition();
        if (mounted) {
          setState(() {
            _currentLocation = LatLng(position.latitude, position.longitude);
            // Move map to current location
            _moveMap(_currentLocation!);
            _reverseGeocode(_currentLocation!);
          });
        }
      }
    } catch (e) {
      // Handle permission errors gracefully
      debugPrint('Error fetching location: $e');
    }
  }

  void _moveMap(LatLng dest) {
    _mapController.move(dest, 13.0);
    _selectedLocation = dest;
  }

  Future<void> _reverseGeocode(LatLng point) async {
    setState(() {
      _isReversing = true;
      _selectedLocation = point;
    });
    HapticFeedback.selectionClick();

    try {
      if (kIsWeb) {
        final mapboxToken = dotenv.get('MAPBOX_ACCESS_TOKEN', fallback: '');
        try {
          final response = await Dio().get(
            'https://api.mapbox.com/geocoding/v5/mapbox.places/${point.longitude},${point.latitude}.json',
            queryParameters: {
              'access_token': mapboxToken,
              'limit': 1,
              'types': 'place,locality,region,country',
            },
          );

          if (response.data != null &&
              (response.data['features'] as List).isNotEmpty) {
            setState(() {
              _selectedCity = response.data['features'][0]['place_name'];
              _searchController.clear();
            });
          }
        } on DioException catch (e) {
          if (e.response?.statusCode == 401) {
            setState(() {
              _selectedCity = "Invalid Mapbox Token";
            });
          }
        }
      } else {
        List<geo.Placemark> placemarks = await geo.placemarkFromCoordinates(
          point.latitude,
          point.longitude,
        );

        if (placemarks.isNotEmpty) {
          geo.Placemark place = placemarks[0];
          setState(() {
            _selectedCity = [
              place.locality,
              place.subAdministrativeArea,
              place.administrativeArea,
              place.country,
            ].where((s) => s != null && s.isNotEmpty).join(", ");
            _searchController.clear();
          });
        }
      }
    } catch (e) {
      setState(() {
        _selectedCity =
            "${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}";
      });
    } finally {
      setState(() => _isReversing = false);
    }
  }

  Future<void> _navigateToSearch() async {
    // Proximity Logic:
    // 1. Try GPS Location (_currentLocation)
    // 2. Fallback to Map Center (_selectedLocation) if no GPS.
    // This ensures search is always relevant to at least what the user is looking at.
    final proximityLocation = _currentLocation ?? _selectedLocation;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchLocationPage(
          initialQuery: _searchController.text,
          userLocation: proximityLocation,
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      final latlng = result['latlng'] as LatLng;
      final name = result['name'] as String;

      setState(() {
        _selectedCity = name;
        _searchController.text = name;
      });
      _moveMap(latlng);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapboxToken = dotenv.get('MAPBOX_ACCESS_TOKEN', fallback: '');
    const mapboxStyle = "mapbox/outdoors-v12";

    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // 1. Map Layer
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation,
              initialZoom: 5.0,
              onTap: (tapPosition, point) {
                FocusManager.instance.primaryFocus?.unfocus();
                sl<AnalyticsService>().trackMapInteraction(
                  point.latitude,
                  point.longitude,
                );
                _reverseGeocode(point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://api.mapbox.com/styles/v1/{id}/tiles/{z}/{x}/{y}?access_token={accessToken}',
                additionalOptions: {
                  'accessToken': mapboxToken,
                  'id': mapboxStyle,
                },
              ),
              MarkerLayer(
                markers: [
                  if (_currentLocation != null)
                    Marker(
                      point: _currentLocation!,
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blueAccent,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Marker(
                    point: _selectedLocation,
                    width: 60,
                    height: 60,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.redAccent,
                      size: 50,
                      shadows: [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 2. Unified Top Search Bar (Back + Search Trigger)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 10,
                bottom: 10,
                left: 16,
                right: 16,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.4), Colors.transparent],
                ),
              ),
              child: GestureDetector(
                onTap: _navigateToSearch,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Back Button Integrated
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.black87,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      // Search Hint / Text
                      Expanded(
                        child: Text(
                          _searchController.text.isEmpty
                              ? "Search restaurants, cities..."
                              : _searchController.text,
                          style: TextStyle(
                            color: _searchController.text.isEmpty
                                ? Colors.grey.shade600
                                : Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Search / Clear Actions
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.grey),
                          onPressed: () {
                            setState(() => _searchController.clear());
                          }, // Prevent tap on parent
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.only(right: 16),
                          child: Icon(Icons.search, color: Colors.blueAccent),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Map Controls (Compass & Location)
          Positioned(
            top: 130, // Just below header (Safe height for standard phones)
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildMapControl(
                  icon: Icons.explore_outlined,
                  onTap: () {
                    _mapController.rotate(0);
                    HapticFeedback.selectionClick();
                  },
                ),
                const SizedBox(height: 12),
                _buildMapControl(
                  icon: Icons.my_location,
                  onTap: () {
                    _fetchCurrentLocation();
                    HapticFeedback.selectionClick();
                  },
                ),
              ],
            ),
          ),

          // 4. Bottom Location Card
          Positioned(
            bottom: 30,
            left: 16,
            right: 16,
            child: FadeInSlide(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1C1E).withOpacity(0.75),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blueAccent.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.pin_drop_rounded,
                                color: Colors.blueAccent,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Selected Location',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _selectedCity,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (_isReversing)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () async {
                              HapticFeedback.lightImpact();
                              // Show Ad
                              await sl<AdService>().showInterstitialAd();

                              if (context.mounted) {
                                sl<UserService>().saveUserInteraction(
                                  location: _selectedLocation,
                                  city: _selectedCity,
                                );
                                Navigator.pop(context, {
                                  'location': _selectedLocation,
                                  'city': _selectedCity,
                                });
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Confirm Location',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapControl({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: Colors.black87, size: 24),
          ),
        ),
      ),
    );
  }
}
