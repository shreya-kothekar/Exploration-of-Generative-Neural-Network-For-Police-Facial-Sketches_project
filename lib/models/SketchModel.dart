class SketchModel {
  String id;
  DateTime createdAt;
  String svgPath;
  String query;
  DateTime updatedAt;

  SketchModel({
    required this.id,
    required this.createdAt,
    required this.svgPath,
    required this.query,
    required this.updatedAt,
  });

  // Convert object to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'svgPath': svgPath,
      'query': query,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create object from Map
  factory SketchModel.fromMap(Map<String, dynamic> map) {
    return SketchModel(
      id: map['id'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      svgPath: map['svgPath'] ?? '',
      query: map['query'] ?? '',
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  // Convert object to string
  @override
  String toString() {
    return 'SketchModel(id: $id, createdAt: $createdAt, svgPath: $svgPath, query: $query, updatedAt: $updatedAt)';
  }
}
