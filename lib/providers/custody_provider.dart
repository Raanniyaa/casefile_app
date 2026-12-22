import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/custody_model.dart';
import '../models/evidence_model.dart';
import '../models/user_model.dart';

class CustodyProvider extends ChangeNotifier {
  final _client = Supabase.instance.client;

  // Ek evidence ke transfers (purane pehle)
  List<CustodyModel> logs = [];

  // Mere liye aayi hui Pending requests
  List<CustodyModel> inbox = [];

  bool isLoading = false;
  String? errorMessage;

  int get pendingCount => inbox.length;

  // Is evidence par koi Pending transfer hai?
  CustodyModel? get pendingLog {
    for (final l in logs) {
      if (l.isPending) return l;
    }
    return null;
  }

  // Aakhri transfer jo Accept hua
  CustodyModel? get _lastAccepted {
    for (var i = logs.length - 1; i >= 0; i--) {
      if (logs[i].isAccepted) return logs[i];
    }
    return null;
  }

  // Abhi evidence kis ke paas hai (naam)
  String currentHolderName(EvidenceModel evidence) =>
      _lastAccepted?.toUser ?? evidence.collectorName;

  // Abhi evidence kis ke paas hai (id)
  String? currentHolderId(EvidenceModel evidence) =>
      _lastAccepted?.toUserId ?? evidence.collectedBy;

  // Ek evidence ke saare transfers laao
  Future<void> loadLogs(String evidenceId, {bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      errorMessage = null;
      logs = [];
      notifyListeners();
    }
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

  // Mere liye aayi Pending requests laao
  Future<void> loadInbox() async {
    final myId = _client.auth.currentUser?.id;
    if (myId == null) return;
    try {
      final data = await _client
          .from('custody_log')
          .select('*, evidence(type, description)')
          .eq('to_user_id', myId)
          .eq('status', 'Pending')
          .order('timestamp', ascending: false);
      inbox = data.map((row) => CustodyModel.fromJson(row)).toList();
    } catch (e) {
      debugPrint('loadInbox error: $e');
    }
    notifyListeners();
  }

  // Naya transfer bhejo (status Pending hoga)
  Future<bool> requestTransfer({
    required EvidenceModel evidence,
    required UserModel toUser,
    required String reason,
  }) async {
    try {
      if (pendingLog != null) {
        errorMessage = 'A transfer is already waiting for a response.';
        notifyListeners();
        return false;
      }
      await _client.from('custody_log').insert({
        'evidence_id': evidence.id,
        'from_user': currentHolderName(evidence),
        'from_user_id': currentHolderId(evidence),
        'to_user': toUser.name,
        'to_user_id': toUser.id,
        'reason': reason,
        'status': 'Pending',
      });
      await loadLogs(evidence.id, silent: true);
      return true;
    } catch (e) {
      debugPrint('requestTransfer error: $e');
      errorMessage = 'Could not send the transfer.';
      notifyListeners();
      return false;
    }
  }

  // Accept ya Reject karo
  Future<bool> respond({
    required CustodyModel log,
    required bool accept,
    String? note,
  }) async {
    try {
      final updated = await _client
          .from('custody_log')
          .update({
        'status': accept ? 'Accepted' : 'Rejected',
        'response_note': note,
        'responded_at': DateTime.now().toUtc().toIso8601String(),
      })
          .eq('id', log.id)
          .eq('status', 'Pending')
          .select();

      if (updated.isEmpty) {
        errorMessage = 'This transfer was already answered or is not for you.';
        notifyListeners();
        return false;
      }

      // Agar yahi evidence khuli hai to uski history bhi taza karo
      if (logs.any((l) => l.id == log.id)) {
        await loadLogs(log.evidenceId, silent: true);
      }
      await loadInbox();
      return true;
    } catch (e) {
      debugPrint('respond error: $e');
      errorMessage = 'Could not save your answer.';
      notifyListeners();
      return false;
    }
  }

  // Bhejne wala apni Pending request wapas le le
  Future<bool> cancelTransfer(CustodyModel log) async {
    try {
      final deleted = await _client
          .from('custody_log')
          .delete()
          .eq('id', log.id)
          .eq('status', 'Pending')
          .select();

      if (deleted.isEmpty) {
        errorMessage = 'This transfer was already answered.';
        notifyListeners();
        return false;
      }
      await loadLogs(log.evidenceId, silent: true);
      return true;
    } catch (e) {
      debugPrint('cancelTransfer error: $e');
      errorMessage = 'Could not cancel the transfer.';
      notifyListeners();
      return false;
    }
  }
}