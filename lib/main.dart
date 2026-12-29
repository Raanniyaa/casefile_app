import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'providers/auth_provider.dart';
import 'providers/case_provider.dart';
import 'providers/custody_provider.dart';
import 'providers/evidence_provider.dart';
import 'providers/user_provider.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/noir_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Yahan app Supabase se connect hoti hai
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CaseProvider()),
        ChangeNotifierProvider(create: (_) => EvidenceProvider()),
        ChangeNotifierProvider(create: (_) => CustodyProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const CasefileApp(),
    ),
  );
}

class CasefileApp extends StatelessWidget {
  const CasefileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Casefile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      // Noir background har screen ke peeche
      builder: (context, child) =>
          NoirBackground(child: child ?? const SizedBox.shrink()),
      home: const SplashScreen(),
    );
  }
}