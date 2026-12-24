class PresetLocation {
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String category;

  const PresetLocation({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.category,
  });
}

class PresetLocations {
  PresetLocations._();

  static const List<PresetLocation> items = [
    PresetLocation(
      name: 'Home',
      address: 'Indiranagar 100 Feet Road, Bengaluru',
      latitude: 12.9784,
      longitude: 77.6408,
      category: 'Personal',
    ),
    PresetLocation(
      name: 'Office',
      address: 'MG Road Central District, Bengaluru',
      latitude: 12.9756,
      longitude: 77.6066,
      category: 'Work',
    ),
    PresetLocation(
      name: 'College Campus',
      address: 'Jayanagar 4th Block, Bengaluru',
      latitude: 12.9250,
      longitude: 77.5938,
      category: 'Study',
    ),
    PresetLocation(
      name: 'Grocery Store',
      address: 'Koramangala 5th Block, Bengaluru',
      latitude: 12.9352,
      longitude: 77.6245,
      category: 'Errands',
    ),
    PresetLocation(
      name: 'City Pharmacy',
      address: 'Residency Road, Bengaluru',
      latitude: 12.9719,
      longitude: 77.6033,
      category: 'Health',
    ),
    PresetLocation(
      name: 'Fitness Gym',
      address: 'HSR Layout Sector 2, Bengaluru',
      latitude: 12.9121,
      longitude: 77.6446,
      category: 'Wellness',
    ),
    PresetLocation(
      name: 'City Park',
      address: 'Cubbon Park Main Gate, Bengaluru',
      latitude: 12.9763,
      longitude: 77.5929,
      category: 'Personal',
    ),
  ];
}
