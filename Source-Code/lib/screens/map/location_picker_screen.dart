import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/preset_locations.dart';
import '../../core/theme/app_theme.dart';
import '../../services/location_service.dart';

class PickedLocation {
  final String name;
  final double latitude;
  final double longitude;

  const PickedLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}

class LocationPickerScreen extends StatefulWidget {
  final LocationService locationService;
  final PickedLocation? initialLocation;
  final double radiusMeters;

  const LocationPickerScreen({
    super.key,
    required this.locationService,
    this.initialLocation,
    this.radiusMeters = AppConstants.defaultGeofenceRadiusMeters,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final MapController _mapController = MapController();
  late final TextEditingController _nameController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  late LatLng _selected;
  bool _locating = false;
  bool _manualMode = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialLocation;
    _selected = LatLng(
      initial?.latitude ?? AppConstants.defaultLatitude,
      initial?.longitude ?? AppConstants.defaultLongitude,
    );
    _nameController = TextEditingController(text: initial?.name ?? 'Pinned Place');
    _latController =
        TextEditingController(text: _selected.latitude.toStringAsFixed(6));
    _lngController =
        TextEditingController(text: _selected.longitude.toStringAsFixed(6));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _setSelected(LatLng point, {String? name, bool moveMap = false}) {
    setState(() {
      _selected = point;
      _latController.text = point.latitude.toStringAsFixed(6);
      _lngController.text = point.longitude.toStringAsFixed(6);
      if (name != null) _nameController.text = name;
      _statusMessage = null;
    });
    if (moveMap && !_manualMode) {
      try {
        _mapController.move(point, 15.5);
      } catch (_) {}
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _locating = true;
      _statusMessage = null;
    });
    final pos = await widget.locationService.getCurrentPosition();
    if (!mounted) return;
    if (pos == null) {
      setState(() {
        _locating = false;
        _statusMessage =
            'Could not read GPS location. Check permissions or pick a preset/manual location below.';
      });
      return;
    }
    _setSelected(
      LatLng(pos.latitude, pos.longitude),
      name: 'Current Location',
      moveMap: true,
    );
    setState(() => _locating = false);
  }

  void _confirm() {
    final name = _nameController.text.trim();
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    if (name.isEmpty) {
      setState(() => _statusMessage = 'Please enter a label for this location.');
      return;
    }
    if (lat == null || lng == null || lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      setState(() => _statusMessage =
          'Enter valid coordinates (latitude -90..90, longitude -180..180).');
      return;
    }
    Navigator.of(context).pop(
      PickedLocation(name: name, latitude: lat, longitude: lng),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _manualMode = !_manualMode),
            icon: Icon(
              _manualMode ? Icons.map_outlined : Icons.edit_location_alt_outlined,
              size: 18,
            ),
            label: Text(_manualMode ? 'Map' : 'Manual'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Transparent API key / map info notice
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: scheme.primaryContainer.withValues(alpha: 0.45),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Using OpenStreetMap (no Google Maps API key required). Tap the map, pick a preset, or switch to Manual fallback if offline.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _manualMode ? _buildManualFallback(theme, scheme) : _buildMapView(scheme),
          ),

          // Bottom selection sheet
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: PresetLocations.items.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final p = PresetLocations.items[index];
                        return ActionChip(
                          label: Text(p.name, style: const TextStyle(fontSize: 12)),
                          onPressed: () => _setSelected(
                            LatLng(p.latitude, p.longitude),
                            name: p.name,
                            moveMap: true,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Location label',
                            prefixIcon: Icon(Icons.label_outline_rounded),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: _locating ? null : _useCurrentLocation,
                        tooltip: 'Use current GPS location',
                        icon: _locating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.my_location_rounded),
                      ),
                    ],
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _statusMessage!,
                      style: TextStyle(color: scheme.error, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Pin: ${_selected.latitude.toStringAsFixed(5)}, ${_selected.longitude.toStringAsFixed(5)} • Radius: ${widget.radiusMeters.round()} m',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _confirm,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Use This Location'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapView(ColorScheme scheme) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _selected,
            initialZoom: 14.5,
            onTap: (_, point) => _setSelected(point),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.remind_me_there',
            ),
            CircleLayer(
              circles: [
                CircleMarker(
                  point: _selected,
                  radius: widget.radiusMeters,
                  useRadiusInMeter: true,
                  color: AppTheme.primaryTeal.withValues(alpha: 0.18),
                  borderColor: AppTheme.primaryTeal,
                  borderStrokeWidth: 2,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: _selected,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 44,
                    color: scheme.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          top: 10,
          left: 12,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                'Tap anywhere on the map to drop pin',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualFallback(ThemeData theme, ColorScheme scheme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: scheme.secondaryContainer.withValues(alpha: 0.45),
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Offline / Fallback Location Picker: enter coordinates manually or tap any preset place below if map tiles cannot load.',
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _latController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          onChanged: (v) {
            final parsed = double.tryParse(v);
            if (parsed != null && parsed >= -90 && parsed <= 90) {
              setState(() => _selected = LatLng(parsed, _selected.longitude));
            }
          },
          decoration: const InputDecoration(
            labelText: 'Latitude',
            hintText: 'e.g. 12.9716',
            prefixIcon: Icon(Icons.explore_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _lngController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          onChanged: (v) {
            final parsed = double.tryParse(v);
            if (parsed != null && parsed >= -180 && parsed <= 180) {
              setState(() => _selected = LatLng(_selected.latitude, parsed));
            }
          },
          decoration: const InputDecoration(
            labelText: 'Longitude',
            hintText: 'e.g. 77.5946',
            prefixIcon: Icon(Icons.explore_rounded),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Preset Places',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...PresetLocations.items.map(
          (p) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(Icons.place_rounded, color: scheme.primary),
              title: Text(p.name),
              subtitle: Text('${p.address}\n${p.latitude}, ${p.longitude}'),
              isThreeLine: true,
              onTap: () => _setSelected(
                LatLng(p.latitude, p.longitude),
                name: p.name,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
