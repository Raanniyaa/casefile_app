import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/case_model.dart';

class CaseProvider extends ChangeNotifier {
  final _client = Supabase.instance.client;

  List<CaseModel> cases = [];
  bool isLoading = false;
  String? errorMessage;

  // Search aur filters
  String searchQuery = '';
  String statusFilter = 'All';
  String categoryFilter = 'All';

  // Wo cases jo search aur filters se match karte hain
  List<CaseModel> get filteredCases {
    final q = searchQuery.toLowerCase();
    return cases.where((c) {
      final matchSearch = q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q) ||
          c.location.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q);
      final matchStatus = statusFilter == 'All' || c.status == statusFilter;
      final matchCategory =
          categoryFilter == 'All' || c.category == categoryFilter;
      return matchSearch && matchStatus && matchCategory;
    }).toList();
  }

  void setSearch(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void setStatusFilter(String value) {
    statusFilter = value;
    notifyListeners();
  }

  void setCategoryFilter(String value) {
    categoryFilter = value;
    notifyListeners();
  }

  // Saare cases laao (naye pehle)
  Future<void> loadCases() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final data = await _client
          .from('cases')
          .select()
          .order('created_at', ascending: false);
      cases = data.map((row) => CaseModel.fromJson(row)).toList();
    } catch (e) {
      debugPrint('loadCases error: $e');
      errorMessage = 'Could not load cases. Please check your internet.';
    }
    isLoading = false;
    notifyListeners();
  }

  // Naya case daalo
  Future<bool> addCase({
    required String title,
    required String description,
    required String location,
    required String status,
    required String category,
    double? latitude,
    double? longitude,
  }) async {
    try {
      await _client.from('cases').insert({
        'title': title,
        'description': description,
        'location': location,
        'status': status,
        'category': category,
        'latitude': latitude,
        'longitude': longitude,
        'created_by': _client.auth.currentUser!.id,
      });
      await loadCases();
      return true;
    } catch (e) {
      debugPrint('addCase error: $e');
      errorMessage = 'Could not save the case.';
      notifyListeners();
      return false;
    }
  }

  // Case badlo
  Future<bool> updateCase({
    required String id,
    required String title,
    required String description,
    required String location,
    required String status,
    required String category,
    double? latitude,
    double? longitude,
  }) async {
    try {
      await _client.from('cases').update({
        'title': title,
        'description': description,
        'location': location,
        'status': status,
        'category': category,
        'latitude': latitude,
        'longitude': longitude,
      }).eq('id', id);
      await loadCases();
      return true;
    } catch (e) {
      debugPrint('updateCase error: $e');
      errorMessage = 'Could not update the case.';
      notifyListeners();
      return false;
    }
  }

  // Case hatao
  Future<bool> deleteCase(String id) async {
    try {
      await _client.from('cases').delete().eq('id', id);
      await loadCases();
      return true;
    } catch (e) {
      debugPrint('deleteCase error: $e');
      errorMessage = 'Could not delete the case.';
      notifyListeners();
      return false;
    }
  }
}