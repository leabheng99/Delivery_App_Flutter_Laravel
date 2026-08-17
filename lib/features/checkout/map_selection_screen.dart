import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/services/language_service.dart';
import '../../core/services/location_service.dart' hide LatLng;
import '../../models/selected_location.dart';
import '../../widgets/buttons/custom_button.dart';

class MapSelectionScreen extends StatefulWidget {
  final SelectedLocation? initialLocation;

  const MapSelectionScreen({super.key, this.initialLocation});

  @override
  State<MapSelectionScreen> createState() => _MapSelectionScreenState();
}

class _MapSelectionScreenState extends State<MapSelectionScreen> {
  final MapController _mapController = MapController();

  static final LatLngBounds _phnomPenhBounds = LatLngBounds(
    const LatLng(LocationService.phnomPenhMinLat, LocationService.phnomPenhMinLng),
    const LatLng(LocationService.phnomPenhMaxLat, LocationService.phnomPenhMaxLng),
  );

  late LatLng _currentCenter;
  String _previewAddress = '';
  bool _isLoadingAddress = false;
  bool _isLoadingGps = true;
  bool _isOutsideDeliveryZone = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _currentCenter = _resolveInitialCenter(widget.initialLocation);
    _previewAddress = LanguageService.t('loading');
    _initLocation();
  }

  LatLng _resolveInitialCenter(SelectedLocation? location) {
    if (location != null && LocationService.isWithinPhnomPenh(location.latitude, location.longitude)) {
      return LatLng(location.latitude, location.longitude);
    }
    return LatLng(LocationService.defaultCenter.latitude, LocationService.defaultCenter.longitude);
  }

  Future<void> _initLocation() async {
    SelectedLocation? target;

    if (widget.initialLocation != null &&
        LocationService.isWithinPhnomPenh(
          widget.initialLocation!.latitude,
          widget.initialLocation!.longitude,
        )) {
      target = widget.initialLocation;
    } else {
      final saved = await LocationService.loadSavedLocation();
      if (saved != null) {
        target = saved;
      } else {
        target = await LocationService.getCurrentLocation();
      }
    }

    if (!mounted) return;

    if (target != null) {
      _setCenter(target.latitude, target.longitude, target.address);
    } else {
      _setCenter(
        LocationService.defaultCenter.latitude,
        LocationService.defaultCenter.longitude,
        LanguageService.t('drag_map_hint'),
      );
      _updatePreviewAddress();
    }

    setState(() => _isLoadingGps = false);
  }

  void _setCenter(double lat, double lng, String address) {
    _currentCenter = LatLng(lat, lng);
    _previewAddress = address;
    _isOutsideDeliveryZone = !LocationService.isWithinPhnomPenh(lat, lng);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(_currentCenter, 15.0);
    });
  }

  void _onMapMoved(LatLng center) {
    final clamped = LocationService.clampToPhnomPenh(center.latitude, center.longitude);
    _currentCenter = LatLng(clamped.latitude, clamped.longitude);

    if (center.latitude != clamped.latitude || center.longitude != clamped.longitude) {
      _mapController.move(_currentCenter, _mapController.camera.zoom);
    }

    setState(() {
      _isOutsideDeliveryZone = !LocationService.isWithinPhnomPenh(center.latitude, center.longitude);
    });

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 600), _updatePreviewAddress);
  }

  Future<void> _updatePreviewAddress() async {
    if (!mounted) return;

    if (!LocationService.isWithinPhnomPenh(_currentCenter.latitude, _currentCenter.longitude)) {
      setState(() {
        _previewAddress = LanguageService.t('location_outside_pnom_penh');
        _isOutsideDeliveryZone = true;
      });
      return;
    }

    setState(() => _previewAddress = LanguageService.t('loading'));

    final address = await LocationService.reverseGeocode(
      _currentCenter.latitude,
      _currentCenter.longitude,
    );

    if (mounted) {
      setState(() {
        _previewAddress = address;
        _isOutsideDeliveryZone = false;
      });
    }
  }

  Future<void> _goToMyLocation() async {
    setState(() => _isLoadingGps = true);

    final current = await LocationService.getCurrentLocation();
    if (!mounted) return;

    if (current == null) {
      setState(() => _isLoadingGps = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(LanguageService.t('location_outside_or_denied'))),
      );
      _setCenter(
        LocationService.defaultCenter.latitude,
        LocationService.defaultCenter.longitude,
        LanguageService.t('drag_map_hint'),
      );
      await _updatePreviewAddress();
      return;
    }

    _setCenter(current.latitude, current.longitude, current.address);
    setState(() => _isLoadingGps = false);
  }

  Future<void> _confirmLocation() async {
    if (!LocationService.isWithinPhnomPenh(_currentCenter.latitude, _currentCenter.longitude)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LanguageService.t('location_outside_pnom_penh')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoadingAddress = true);

    try {
      final validation = await LocationService.validateCoordinates(
        _currentCenter.latitude,
        _currentCenter.longitude,
      );

      if (validation != LocationValidationResult.valid) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_validationMessage(validation)),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      final address = _previewAddress.isNotEmpty &&
              _previewAddress != LanguageService.t('loading') &&
              _previewAddress != LanguageService.t('location_outside_pnom_penh')
          ? _previewAddress
          : await LocationService.reverseGeocode(_currentCenter.latitude, _currentCenter.longitude);

      final location = SelectedLocation(
        address: address,
        latitude: _currentCenter.latitude,
        longitude: _currentCenter.longitude,
      );

      await LocationService.saveLocation(location);

      if (mounted) {
        Navigator.pop(context, location);
      }
    } on LocationOutsidePhnomPenhException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(LanguageService.t('location_outside_pnom_penh')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingAddress = false);
      }
    }
  }

  String _validationMessage(LocationValidationResult result) {
    switch (result) {
      case LocationValidationResult.invalidNotCambodia:
        return LanguageService.t('location_must_be_cambodia');
      case LocationValidationResult.invalidNotPhnomPenh:
        return LanguageService.t('location_must_be_pnom_penh');
      case LocationValidationResult.invalidOutsideBounds:
        return LanguageService.t('location_outside_pnom_penh');
      case LocationValidationResult.valid:
        return '';
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LanguageService.t('select_location')),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 14.0,
              minZoom: 11.0,
              maxZoom: 18.0,
              cameraConstraint: CameraConstraint.contain(bounds: _phnomPenhBounds),
              onPositionChanged: (position, hasGesture) {
                if (position.center != null) {
                  _onMapMoved(position.center!);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.fluter_c',
              ),
            ],
          ),

          // Delivery zone info
          Positioned(
            top: AppConstants.spacingM,
            left: AppConstants.spacingL,
            right: AppConstants.spacingL,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      LanguageService.t('delivery_pnom_penh_only'),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on_rounded, color: AppColors.primary, size: 52, shadows: [
                  Shadow(color: Colors.black.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 3)),
                ]),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            right: AppConstants.spacingL,
            bottom: 220,
            child: FloatingActionButton(
              heroTag: 'my_location',
              backgroundColor: Colors.white,
              onPressed: _isLoadingGps ? null : _goToMyLocation,
              child: _isLoadingGps
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                    )
                  : const Icon(Icons.my_location_rounded, color: AppColors.primary),
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacingXl,
                AppConstants.spacingL,
                AppConstants.spacingXl,
                AppConstants.spacingXl,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppConstants.radiusXl)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isOutsideDeliveryZone)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppConstants.radiusM),
                        ),
                        child: Text(
                          LanguageService.t('location_outside_pnom_penh'),
                          style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                      ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: AppConstants.spacingM),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                LanguageService.t('selected_address'),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondaryLight,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _previewAddress,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: _isOutsideDeliveryZone ? AppColors.error : null,
                                    ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingL),
                    _isLoadingAddress
                        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                        : CustomButton(
                            text: LanguageService.t('confirm_location'),
                            icon: Icons.check_rounded,
                            onPressed: _isOutsideDeliveryZone ? () {} : _confirmLocation,
                          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
