class Character {
  final int id;
  final String name;
  final String status;
  final String species;
  final String locationName;
  final String image;
  bool isFavorite;

  Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.locationName,
    required this.image,
    this.isFavorite = false,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    String locationName = 'Unknown';
    final locationData = json['location'];
    if (locationData is Map<String, dynamic>) {
      locationName = locationData['name']?.toString() ?? 'Unknown';
    }

    return Character(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? 'Unknown',
      status: json['status']?.toString() ?? 'Unknown',
      species: json['species']?.toString() ?? 'Unknown',
      locationName: locationName,
      image: json['image']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'locationName': locationName,
      'image': image,
    };
  }
}
