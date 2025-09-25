import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';

class LocationPickerWidget extends StatefulWidget {
  final String? initialAddress;
  final Function(String address, double latitude, double longitude)
      onLocationSelected;
  final String title;
  final String hint;

  const LocationPickerWidget({
    super.key,
    this.initialAddress,
    required this.onLocationSelected,
    this.title = 'Select Location',
    this.hint = 'Tap on the map to select location',
  });

  @override
  State<LocationPickerWidget> createState() => _LocationPickerWidgetState();
}

class _LocationPickerWidgetState extends State<LocationPickerWidget> {
  GoogleMapController? _mapController;
  LatLng? _selectedLocation;
  String? _selectedAddress;
  bool _isLoading = true;
  bool _isGettingAddress = false;
  final LocationService _locationService = LocationService();

  // Default location (San Francisco)
  static const LatLng _defaultLocation = LatLng(37.7749, -122.4194);
  LatLng _currentLocation = _defaultLocation;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    try {
      // Try to get current location first
      Position? position = await _locationService.getCurrentPosition();

      if (position != null) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          _selectedLocation = _currentLocation;
        });

        // Get address for current location
        await _getAddressFromLocation(_currentLocation);
      } else {
        // If no current location, use default
        setState(() {
          _selectedLocation = _defaultLocation;
        });
      }
    } catch (e) {
      print('Error initializing location: $e');
      setState(() {
        _selectedLocation = _defaultLocation;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getAddressFromLocation(LatLng location) async {
    setState(() {
      _isGettingAddress = true;
    });

    try {
      String? address = await _locationService.getAddressFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (address != null) {
        setState(() {
          _selectedAddress = address;
        });
      }
    } catch (e) {
      print('Error getting address: $e');
    } finally {
      setState(() {
        _isGettingAddress = false;
      });
    }
  }

  void _onMapTap(LatLng location) {
    setState(() {
      _selectedLocation = location;
    });
    _getAddressFromLocation(location);
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  Future<void> _goToCurrentLocation() async {
    try {
      Position? position = await _locationService.getCurrentPosition();
      if (position != null) {
        LatLng currentLocation = LatLng(position.latitude, position.longitude);
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(currentLocation),
        );
        setState(() {
          _selectedLocation = currentLocation;
        });
        await _getAddressFromLocation(currentLocation);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error getting current location: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _confirmLocation() {
    if (_selectedLocation != null && _selectedAddress != null) {
      widget.onLocationSelected(
        _selectedAddress!,
        _selectedLocation!.latitude,
        _selectedLocation!.longitude,
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFFFCFAF8),
        foregroundColor: const Color(0xFF1C150D),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _confirmLocation,
            child: const Text(
              'Confirm',
              style: TextStyle(
                color: Color(0xFFF2870C),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Map
                Expanded(
                  flex: 3,
                  child: GoogleMap(
                    onMapCreated: _onMapCreated,
                    initialCameraPosition: CameraPosition(
                      target: _selectedLocation ?? _currentLocation,
                      zoom: 15.0,
                    ),
                    onTap: _onMapTap,
                    markers: _selectedLocation != null
                        ? {
                            Marker(
                              markerId: const MarkerId('selected_location'),
                              position: _selectedLocation!,
                              infoWindow: InfoWindow(
                                title: 'Selected Location',
                                snippet:
                                    _selectedAddress ?? 'Loading address...',
                              ),
                            ),
                          }
                        : {},
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    mapType: MapType.normal,
                    zoomControlsEnabled: false,
                  ),
                ),

                // Location details and controls
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFCFAF8),
                      border: Border(
                        top: BorderSide(color: Color(0xFFF4EEE7), width: 1.0),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.hint,
                          style: const TextStyle(
                            color: Color(0xFF9C7649),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Selected address
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4EEE7),
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: const Color(0xFFF2870C),
                              width: 1.0,
                            ),
                          ),
                          child: _isGettingAddress
                              ? const Row(
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    ),
                                    SizedBox(width: 8),
                                    Text('Getting address...'),
                                  ],
                                )
                              : Text(
                                  _selectedAddress ?? 'No address selected',
                                  style: const TextStyle(
                                    color: Color(0xFF1C150D),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                        ),

                        const SizedBox(height: 12),

                        // Action buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _goToCurrentLocation,
                                icon: const Icon(Icons.my_location, size: 18),
                                label: const Text('Current Location'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF4EEE7),
                                  foregroundColor: const Color(0xFF1C150D),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _confirmLocation,
                                icon: const Icon(Icons.check, size: 18),
                                label: const Text('Select Location'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF2870C),
                                  foregroundColor: const Color(0xFF1C150D),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
