import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import '../widgets/glass_container.dart';
import 'package:weather_aura/core/services/analytics_service.dart';
import 'package:weather_aura/core/services/user_service.dart';
import 'package:weather_aura/injection_container.dart';
import 'package:geolocator/geolocator.dart';
import '../widgets/fade_in_slide.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  LatLng _selectedLocation = const LatLng(20.5937, 78.9629); // Default to India
  String _selectedCity = "Tap to select location";
  bool _isReversing = false;
  LatLng? _currentLocation;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        final position = await Geolocator.getCurrentPosition();
        if (mounted) {
          setState(() {
            _currentLocation = LatLng(position.latitude, position.longitude);
            // Optional: Move map to current location initially?
            _mapController.move(_currentLocation!, 10.0);
            _selectedLocation = _currentLocation!;
            _reverseGeocode(_currentLocation!);
          });
        }
      }
    } catch (e) {
      // Ignore errors, just don't show the blue circle
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    setState(() {
      _isReversing = true;
      _selectedLocation = point;
    });

    try {
      if (kIsWeb) {
        // Use Mapbox Geocoding API for Web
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
            });
          }
        } on DioException catch (e) {
          if (e.response?.statusCode == 401) {
            setState(() {
              _selectedCity = "Invalid Mapbox Token. Check assets/.env";
            });
          } else {
            rethrow;
          }
        }
      } else {
        // Use native geocoding for Mobile/Desktop
        List<geo.Placemark> placemarks = await geo.placemarkFromCoordinates(
          point.latitude,
          point.longitude,
        );

        if (placemarks.isNotEmpty) {
          geo.Placemark place = placemarks[0];
          setState(() {
            _selectedCity = [
              place.locality,
              place.administrativeArea,
              place.country,
            ].where((s) => s != null && s.isNotEmpty).join(", ");
          });
        }
      }
    } catch (e) {
      setState(() {
        _selectedCity =
            "Coordinate: ${point.latitude.toStringAsFixed(2)}, ${point.longitude.toStringAsFixed(2)}";
      });
    } finally {
      setState(() => _isReversing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapboxToken = dotenv.get('MAPBOX_ACCESS_TOKEN', fallback: '');
    // Using a style that suits a weather app better (Outdoors)
    const mapboxStyle = "mapbox/outdoors-v12";

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pick Location',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation,
              initialZoom: 5.0,
              onTap: (tapPosition, point) {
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
                      width: 20,
                      height: 20,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blueAccent,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Marker(
                    point: _selectedLocation,
                    width: 80,
                    height: 80,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.redAccent,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Selection Card
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: FadeInSlide(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: GlassContainer(
                    opacity: 0.2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.location_city,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Selected Area',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    _selectedCity,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (_isReversing)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              sl<UserService>().saveUserInteraction(
                                location: _selectedLocation,
                                city: _selectedCity,
                              );
                              Navigator.pop(context, {
                                'location': _selectedLocation,
                                'city': _selectedCity,
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Confirm Location',
                              style: TextStyle(fontWeight: FontWeight.bold),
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
}
