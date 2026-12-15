class CustodyModel {
  final String id;
  final String evidenceId;
  final String fromUser;
  final String toUser;
  final String reason;
  final DateTime timestamp;

  CustodyModel({
    required this.id,
    required this.evidenceId,
    required this.fromUser,
    required this.toUser,
    required this.reason,
    required this.timestamp,
  });

  // Supabase se aayi row ko CustodyModel banata hai
  factory CustodyModel.fromJson(Map<String, dynamic> json) {
    return CustodyModel(
      id: json['id'],
      evidenceId: json['evidence_id'],
      fromUser: json['from_user'] ?? 'Unknown',
      toUser: json['to_user'] ?? 'Unknown',
      reason: json['reason'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  String get dateText {
    final d = timestamp.toLocal();
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}  $hour:$minute';
  }
}