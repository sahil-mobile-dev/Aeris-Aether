import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart'; // Added Geolocator
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';

class SearchLocationPage extends StatefulWidget {
  final String initialQuery;
  final LatLng? userLocation;

  const SearchLocationPage({
    super.key,
    this.initialQuery = '',
    this.userLocation,
  });

  @override
  State<SearchLocationPage> createState() => _SearchLocationPageState();
}

class _SearchLocationPageState extends State<SearchLocationPage> {
  final TextEditingController _controller = TextEditingController();
  final Box _historyBox = Hive.box('search_history');
  List<String> _history = [];
  List<Map<String, dynamic>> _suggestions = [];
  Timer? _debounce;
  bool _isLoading = false;
  LatLng? _proximityLocation; // To store the effective location for bias

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialQuery;
    _history = _historyBox
        .get('recents', defaultValue: <String>[])!
        .cast<String>()
        .toList();

    // Initialize with passed location, but try to fetch fresh one
    _proximityLocation = widget.userLocation;
    _ensureFreshLocation();
  }

  /// Explicitly fetch location to guarantee we have the latest Lat/Lng for proximity
  Future<void> _ensureFreshLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        final position = await Geolocator.getCurrentPosition();
        if (mounted) {
          setState(() {
            _proximityLocation = LatLng(position.latitude, position.longitude);
          });
        }
      }
    } catch (e) {
      // Ignore errors, stick to existing proximityLocation or null
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }

    setState(() => _isLoading = true);
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => _fetchSuggestions(query),
    );
  }

  Future<void> _fetchSuggestions(String query) async {
    try {
      final mapboxToken = dotenv.get('MAPBOX_ACCESS_TOKEN', fallback: '');

      final Map<String, dynamic> queryParams = {
        'access_token': mapboxToken,
        'limit': 10,
        'types': 'place,locality,region,country,neighborhood,poi,address',
      };

      // Use the confirmed _proximityLocation
      if (_proximityLocation != null) {
        queryParams['proximity'] =
            '${_proximityLocation!.longitude},${_proximityLocation!.latitude}';
      }

      final response = await Dio().get(
        'https://api.mapbox.com/geocoding/v5/mapbox.places/$query.json',
        queryParameters: queryParams,
      );

      if (response.data != null) {
        final features = response.data['features'] as List;
        setState(() {
          _suggestions = features.map((e) {
            final center = e['center']; // [lng, lat]
            return {
              'name': e['place_name'] as String,
              'latlng': LatLng(center[1], center[0]),
            };
          }).toList();
        });
      }
    } catch (e) {
      // Handle error cleanly
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSuggestionTap(Map<String, dynamic> item) {
    _addToHistory(item['name']);
    Navigator.pop(context, item);
  }

  void _addToHistory(String name) {
    _history.remove(name);
    _history.insert(0, name);
    if (_history.length > 10) _history = _history.sublist(0, 10);
    _historyBox.put('recents', _history);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search restaurants, cities...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey.shade400),
          ),
          style: const TextStyle(fontSize: 18, color: Colors.black87),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.grey),
              onPressed: () {
                _controller.clear();
                _onSearchChanged('');
              },
            ),
        ],
      ),
      body: _buildList(),
    );
  }

  Widget _buildList() {
    if (_controller.text.isEmpty) {
      // History List
      if (_history.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history, size: 60, color: Colors.grey.shade200),
              const SizedBox(height: 16),
              Text(
                'No recent searches',
                style: TextStyle(color: Colors.grey.shade400),
              ),
            ],
          ),
        );
      }
      return ListView.builder(
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final item = _history[index];
          return ListTile(
            leading: const Icon(Icons.history, color: Colors.grey),
            title: Text(item),
            onTap: () {
              _controller.text = item;
              _onSearchChanged(item);
            },
            trailing: IconButton(
              icon: const Icon(Icons.close, size: 18, color: Colors.grey),
              onPressed: () {
                setState(() {
                  _history.removeAt(index);
                  _historyBox.put('recents', _history);
                });
              },
            ),
          );
        },
      );
    }

    // Suggestions List
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (_suggestions.isEmpty) {
      return Center(
        child: Text(
          'No results found',
          style: TextStyle(color: Colors.grey.shade500),
        ),
      );
    }

    return ListView.separated(
      itemCount: _suggestions.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, indent: 16, endIndent: 16),
      itemBuilder: (context, index) {
        final item = _suggestions[index];
        return ListTile(
          leading: const Icon(
            Icons.location_on_outlined,
            color: Colors.blueAccent,
          ),
          title: Text(item['name']),
          onTap: () => _onSuggestionTap(item),
        );
      },
    );
  }
}
