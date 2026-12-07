/// Independent domain entity representing a Mumbai railway station.
///
/// Stations are never grouped into railway line categories (such as Western,
/// Central, or Harbour) and carry no synthesized distances or coordinates.
class Station {
  const Station({
    required this.id,
    required this.name,
    required this.slug,
    required this.city,
    this.isActive = true,
  });

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      city: (json['city'] as String?) ?? 'Mumbai',
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }

  final String id;
  final String name;
  final String slug;
  final String city;
  final bool isActive;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'slug': slug,
      'city': city,
      'is_active': isActive,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Station &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            name == other.name &&
            slug == other.slug &&
            city == other.city &&
            isActive == other.isActive;
  }

  @override
  int get hashCode => Object.hash(id, name, slug, city, isActive);
}
