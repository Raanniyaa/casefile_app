class CustodyModel {
  final String id;
  final String evidenceId;
  final String fromUser;
  final String toUser;
  final String? fromUserId;
  final String? toUserId;
  final String reason;
  final String status; // Pending, Accepted ya Rejected
  final String? responseNote;
  final DateTime? respondedAt;
  final DateTime timestamp;

  // Inbox ke liye: transfer kis evidence ka hai
  final String? evidenceType;
  final String? evidenceDescription;

  CustodyModel({
    required this.id,
    required this.evidenceId,
    required this.fromUser,
    required this.toUser,
    required this.fromUserId,
    required this.toUserId,
    required this.reason,
    required this.status,
    required this.responseNote,
    required this.respondedAt,
    required this.timestamp,
    this.evidenceType,
    this.evidenceDescription,
  });

  // Supabase se aayi row ko CustodyModel banata hai
  factory CustodyModel.fromJson(Map<String, dynamic> json) {
    final ev = json['evidence'];
    final responded = json['responded_at'];
    return CustodyModel(
      id: json['id'],
      evidenceId: json['evidence_id'],
      fromUser: json['from_user'] ?? 'Unknown',
      toUser: json['to_user'] ?? 'Unknown',
      fromUserId: json['from_user_id'],
      toUserId: json['to_user_id'],
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'Pending',
      responseNote: json['response_note'],
      respondedAt: responded == null ? null : DateTime.parse(responded),
      timestamp: DateTime.parse(json['timestamp']),
      evidenceType: ev is Map ? ev['type'] : null,
      evidenceDescription: ev is Map ? ev['description'] : null,
    );
  }

  bool get isPending => status == 'Pending';
  bool get isAccepted => status == 'Accepted';
  bool get isRejected => status == 'Rejected';

  static String _format(DateTime date) {
    final d = date.toLocal();
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}  $hour:$minute';
  }

  String get dateText => _format(timestamp);

  String get respondedText =>
      respondedAt == null ? '' : _format(respondedAt!);
}