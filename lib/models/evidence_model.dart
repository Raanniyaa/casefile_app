class EvidenceModel {
  final String id;
  final String caseId;
  final String type;
  final String description;
  final String? photoUrl;
  final String? collectedBy;
  final String collectorName;
  final DateTime createdAt;

  EvidenceModel({
    required this.id,
    required this.caseId,
    required this.type,
    required this.description,
    required this.photoUrl,
    required this.collectedBy,
    required this.collectorName,
    required this.createdAt,
  });

  // Evidence ki qismein
  static const List<String> types = [
    'Fingerprint',
    'Weapon',
    'Document',
    'Digital',
    'Clothing',
    'Biological',
    'Other',
  ];

  // Supabase se aayi row ko EvidenceModel banata hai
  factory EvidenceModel.fromJson(Map<String, dynamic> json) {
    final user = json['users'];
    return EvidenceModel(
      id: json['id'],
      caseId: json['case_id'],
      type: json['type'] ?? 'Other',
      description: json['description'] ?? '',
      photoUrl: json['photo_url'],
      collectedBy: json['collected_by'],
      collectorName: (user is Map ? user['name'] : null) ?? 'Unknown',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  String get dateText {
    final d = createdAt.toLocal();
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}  $hour:$minute';
  }
}