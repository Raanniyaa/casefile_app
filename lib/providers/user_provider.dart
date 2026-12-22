import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  final _client = Supabase.instance.client;

  List<UserModel> users = [];
  bool isLoading = false;
  String? errorMessage;

  // App ke saare users laao
  Future<void> loadUsers() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final data = await _client.from('users').select().order('name');
      users = data.map((row) => UserModel.fromJson(row)).toList();
    } catch (e) {
      debugPrint('loadUsers error: $e');
      errorMessage = 'Could not load users.';
    }
    isLoading = false;
    notifyListeners();
  }
}