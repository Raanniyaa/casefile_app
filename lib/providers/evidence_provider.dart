import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/evidence_model.dart';

class EvidenceProvider extends ChangeNotifier {
  final _client = Supabase.instance.client;

  List<EvidenceModel> evidenceList = [];
  bool isLoading = false;
  String? errorMessage;

  // Ek case ki saari evidence laao
  Future<void> loadEvidence(String caseId) async {
    isLoading = true;
    errorMessage = null;
    evidenceList = [];
    notifyListeners();
    try {
      final data = await _client
          .from('evidence')
          .select('*, users(name)')
          .eq('case_id', caseId)
          .order('created_at', ascending: false);
      evidenceList = data.map((row) => EvidenceModel.fromJson(row)).toList();
    } catch (e) {
      debugPrint('loadEvidence error: $e');
      errorMessage = 'Could not load evidence. Please check your internet.';
    }
    isLoading = false;
    notifyListeners();
  }

  // QR se mili id par evidence dhoondo (nahi mili to null)
  Future<EvidenceModel?> findEvidenceById(String id) async {
    try {
      final data = await _client
          .from('evidence')
          .select('*, users(name)')
          .eq('id', id)
          .maybeSingle();
      if (data == null) return null;
      return EvidenceModel.fromJson(data);
    } catch (e) {
      debugPrint('findEvidenceById error: $e');
      return null;
    }
  }

  // Photo Supabase Storage mein upload karo aur uska link wapas do
  Future<String> _uploadPhoto(String caseId, File photo) async {
    final path = '$caseId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage.from('evidence-photos').upload(path, photo);
    return _client.storage.from('evidence-photos').getPublicUrl(path);
  }

  // Nayi evidence daalo (photo optional hai)
  Future<bool> addEvidence({
    required String caseId,
    required String type,
    required String description,
    File? photo,
  }) async {
    try {
      String? photoUrl;
      if (photo != null) {
        photoUrl = await _uploadPhoto(caseId, photo);
      }
      await _client.from('evidence').insert({
        'case_id': caseId,
        'type': type,
        'description': description,
        'photo_url': photoUrl,
        'collected_by': _client.auth.currentUser!.id,
      });
      await loadEvidence(caseId);
      return true;
    } catch (e) {
      debugPrint('addEvidence error: $e');
      errorMessage = 'Could not save the evidence.';
      notifyListeners();
      return false;
    }
  }

  // Evidence hatao
  Future<bool> deleteEvidence(String id, String caseId) async {
    try {
      await _client.from('evidence').delete().eq('id', id);
      await loadEvidence(caseId);
      return true;
    } catch (e) {
      debugPrint('deleteEvidence error: $e');
      errorMessage = 'Could not delete the evidence.';
      notifyListeners();
      return false;
    }
  }
}