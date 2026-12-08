/// Editorial mood category for cafe discovery in VIBORA.
class Mood {
  const Mood({
    required this.id,
    required this.name,
    required this.slug,
    required this.tagline,
    required this.editorialNote,
    required this.accentHex,
  });

  final String id;
  final String name;
  final String slug;
  final String tagline;
  final String editorialNote;
  final int accentHex;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Mood &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            slug == other.slug;
  }

  @override
  int get hashCode => Object.hash(id, slug);
}
