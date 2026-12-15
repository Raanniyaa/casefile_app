import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/custody_model.dart';

class CustodyProvider extends ChangeNotifier {
  final _client = Supabase.instance.client;

  // Purane transfer pehle, naye baad mein
  List<CustodyModel> logs = [];
  bool isLoading = false;
  String? errorMessage;

  // Ek evidence ke saare transfers laao
  Future<void> loadLogs(String evidenceId) async {
    isLoading = true;
    errorMessage = null;
    logs = [];
    notifyListeners();
    try {
      final data = await _client
          .from('custody_log')
          .select()
          .eq('evidence_id', evidenceId)
          .order('timestamp', ascending: true);
      logs = data.map((row) => CustodyModel.fromJson(row)).toList();
    } catch (e) {
      debugPrint('loadLogs error: $e');
      errorMessage = 'Could not load custody history.';
    }
    isLoading = false;
    notifyListeners();
  }

  // Abhi evidence kis ke paas hai
  String currentHolder(String collectorName) {
    if (logs.isEmpty) return collectorName;
    return logs.last.toUser;
  }

  // Naya transfer record karo
  Future<bool> addTransfer({
    required String evidenceId,
    required String fromUser,
    required String toUser,
    required String reason,
  }) async {
    try {
      await _client.from('custody_log').insert({
        'evidence_id': evidenceId,
        'from_user': fromUser,
        'to_user': toUser,
        'reason': reason,
      });
      await loadLogs(evidenceId);
      return true;
    } catch (e) {
      debugPrint('addTransfer error: $e');
      errorMessage = 'Could not save the transfer.';
      notifyListeners();
      return false;
    }
  }
}