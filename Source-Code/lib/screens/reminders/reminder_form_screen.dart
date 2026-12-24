import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/reminder.dart';
import '../../state/app_controller.dart';
import '../map/location_picker_screen.dart';

class ReminderFormScreen extends StatefulWidget {
  final AppController controller;
  final Reminder? existing;

  const ReminderFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  @override
  State<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends State<ReminderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late ReminderType _type;
  late ReminderPriority _priority;
  late double _radiusMeters;
  double? _latitude;
  double? _longitude;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final defaultDt = e?.scheduledAt ?? DateTime.now().add(const Duration(hours: 1));
    _titleController = TextEditingController(text: e?.title ?? '');
    _descriptionController = TextEditingController(text: e?.description ?? '');
    _locationController = TextEditingController(text: e?.locationName ?? '');
    _selectedDate = DateTime(defaultDt.year, defaultDt.month, defaultDt.day);
    _selectedTime = TimeOfDay(hour: defaultDt.hour, minute: defaultDt.minute);
    _type = e?.type ?? ReminderType.arrival;
    _priority = e?.priority ?? ReminderPriority.medium;
    _radiusMeters = e?.radiusMeters ?? widget.controller.settings.defaultRadiusMeters;
    _latitude = e?.latitude;
    _longitude = e?.longitude;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _openLocationPicker() async {
    final initial = (_latitude != null && _longitude != null)
        ? PickedLocation(
            name: _locationController.text.trim().isEmpty
                ? 'Selected Place'
                : _locationController.text.trim(),
            latitude: _latitude!,
            longitude: _longitude!,
          )
        : null;

    final result = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          locationService: widget.controller.locationService,
          initialLocation: initial,
          radiusMeters: _radiusMeters,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _locationController.text = result.name;
        _latitude = result.latitude;
        _longitude = result.longitude;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final scheduledAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        scheduledAt: scheduledAt,
        locationName: _type.usesLocation ? _locationController.text.trim() : '',
        latitude: _type.usesLocation ? _latitude : null,
        longitude: _type.usesLocation ? _longitude : null,
        clearCoordinates: !_type.usesLocation,
        radiusMeters: _radiusMeters,
        type: _type,
        priority: _priority,
        isGeofenceActive: _type.usesLocation && !widget.existing!.isCompleted,
      );
      await widget.controller.updateReminder(updated);
    } else {
      await widget.controller.addReminder(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        scheduledAt: scheduledAt,
        locationName: _type.usesLocation ? _locationController.text.trim() : '',
        latitude: _type.usesLocation ? _latitude : null,
        longitude: _type.usesLocation ? _longitude : null,
        radiusMeters: _radiusMeters,
        type: _type,
        priority: _priority,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final combinedDt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Reminder' : 'New Reminder'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title *',
                hintText: 'e.g. Buy groceries',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Please enter a reminder title.';
                }
                if (v.trim().length < 2) {
                  return 'Title should be at least 2 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Add helpful notes or checklist items...',
                prefixIcon: Icon(Icons.notes_rounded),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),

            Text(
              'Reminder Type',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReminderType.values.map((t) {
                final selected = _type == t;
                return ChoiceChip(
                  label: Text(t.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _type = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Date & Time
            Row(
              children: [
                Expanded(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _pickDate,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.calendar_today_rounded,
                                    size: 16, color: scheme.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    DateFormatter.formatShortDate(combinedDt),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _pickTime,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Time',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 16, color: scheme.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    DateFormatter.formatTime(combinedDt),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Location & Geofence
            if (_type.usesLocation) ...[
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Location *',
                  hintText: 'Pick on map or type a place name',
                  prefixIcon: const Icon(Icons.place_outlined),
                  suffixIcon: IconButton(
                    tooltip: 'Pick on map',
                    icon: const Icon(Icons.map_rounded),
                    onPressed: _openLocationPicker,
                  ),
                ),
                validator: (v) {
                  if (_type.usesLocation && (v == null || v.trim().isEmpty)) {
                    return 'Select a location for this alert type.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _openLocationPicker,
                icon: const Icon(Icons.pin_drop_rounded),
                label: Text(
                  _latitude != null && _longitude != null
                      ? 'Change Map Pin (${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)})'
                      : 'Choose Location on Map / GPS',
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.radar_rounded, color: scheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Geofence Radius',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${_radiusMeters.round()} m',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        min: AppConstants.minGeofenceRadiusMeters,
                        max: AppConstants.maxGeofenceRadiusMeters,
                        divisions: 19,
                        value: _radiusMeters.clamp(
                          AppConstants.minGeofenceRadiusMeters,
                          AppConstants.maxGeofenceRadiusMeters,
                        ),
                        label: '${_radiusMeters.round()} m',
                        onChanged: (v) => setState(() => _radiusMeters = v),
                      ),
                      Text(
                        'Alerts trigger when crossing the ${_radiusMeters.round()} m boundary (${_type.shortLabel}).',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],

            Text(
              'Priority',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<ReminderPriority>(
              segments: ReminderPriority.values
                  .map(
                    (p) => ButtonSegment<ReminderPriority>(
                      value: p,
                      label: Text(p.label),
                    ),
                  )
                  .toList(),
              selected: {_priority},
              onSelectionChanged: (values) {
                setState(() => _priority = values.first);
              },
            ),
            const SizedBox(height: 26),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(_isEditing ? 'Save Changes' : 'Save Reminder'),
            ),
          ],
        ),
      ),
    );
  }
}
