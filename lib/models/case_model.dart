class CaseModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final String status;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  CaseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });

  // Supabase se aayi row ko CaseModel banata hai
  factory CaseModel.fromJson(Map<String, dynamic> json) {
    return CaseModel(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      status: json['status'] ?? 'Open',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  // Kya GPS location save hai?
  bool get hasGps => latitude != null && longitude != null;

  String get gpsText =>
      '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}';

  String get dateText {
    final d = createdAt.toLocal();
    return '${d.day}/${d.month}/${d.year}';
  }
}