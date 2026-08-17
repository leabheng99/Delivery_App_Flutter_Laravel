import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';

class TrackOrderScreen extends StatefulWidget {
  const TrackOrderScreen({super.key});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  final MapController _mapController = MapController();
  LatLng _restaurantLocation = const LatLng(11.5564, 104.9282); // Phnom Penh Center
  LatLng? _userLocation;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    
    Position? position;
    if (serviceEnabled) {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        try {
          position = await Geolocator.getCurrentPosition();
        } catch (_) {}
      }
    }

    if (mounted) {
      setState(() {
        if (position != null &&
            position.latitude >= 11.44 && position.latitude <= 11.72 &&
            position.longitude >= 104.75 && position.longitude <= 105.08) {
          // Real location is within Phnom Penh
          _userLocation = LatLng(position.latitude, position.longitude);
          _restaurantLocation = LatLng(position.latitude + 0.01, position.longitude + 0.01);
        } else {
          // Default mock location in Phnom Penh (e.g. Independence Monument area)
          _userLocation = const LatLng(11.5580, 104.9200);
          _restaurantLocation = const LatLng(11.5564, 104.9282);
        }
      });
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_userLocation != null) {
          final bounds = LatLngBounds.fromPoints([_restaurantLocation, _userLocation!]);
          _mapController.fitCamera(CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50.0)));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Order'),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _restaurantLocation,
                initialZoom: 13.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.fluter_c',
                ),
                if (_userLocation != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_restaurantLocation, _userLocation!],
                        color: AppColors.primary,
                        strokeWidth: 4.0,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _restaurantLocation,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.store, color: Colors.blue, size: 40),
                    ),
                    if (_userLocation != null)
                      Marker(
                        point: _userLocation!,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.delivery_dining, color: AppColors.primary, size: 40),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingXl),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppConstants.radiusL)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Estimated Delivery Time', style: Theme.of(context).textTheme.bodyMedium),
                        Text('15-20 min', style: Theme.of(context).textTheme.displayMedium),
                      ],
                    ),
                    Text('In Transit', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingXxl),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 25,
                      backgroundImage: AssetImage('assets/images/emptyuser.png'),
                    ),
                    const SizedBox(width: AppConstants.spacingM),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('John Doe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('Delivery Partner'),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.call, color: AppColors.primary),
                      onPressed: () {},
                      style: IconButton.styleFrom(backgroundColor: AppColors.primary.withOpacity(0.1)),
                    ),
                    const SizedBox(width: AppConstants.spacingS),
                    IconButton(
                      icon: const Icon(Icons.chat, color: AppColors.primary),
                      onPressed: () {},
                      style: IconButton.styleFrom(backgroundColor: AppColors.primary.withOpacity(0.1)),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingXxl),
                _buildTimeline(context, 'Order Confirmed', '10:30 AM', true),
                _buildTimeline(context, 'Preparing Food', '10:35 AM', true),
                _buildTimeline(context, 'Food on the way', '10:45 AM', true, isLast: true),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTimeline(BuildContext context, String title, String time, bool isCompleted, {bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.primary : Colors.grey[300],
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: isCompleted ? AppColors.primary : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: AppConstants.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(time, style: Theme.of(context).textTheme.bodySmall),
              if (!isLast) const SizedBox(height: 10),
            ],
          ),
        ),
      ],
    );
  }
}
