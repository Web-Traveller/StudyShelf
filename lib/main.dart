import 'package:flutter/material.dart';
import 'core/services/supabase_service.dart';
import 'features/library/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseService().initialize(
    url: 'https://pythnnobfihewryacekg.supabase.co',
    anonKey: 'sb_publishable_23O_ni_oZb6MbgcSCUeN-w_hFzw4cvk',
  );

  runApp(const StudyShelfApp());
}

class StudyShelfApp extends StatelessWidget {
  const StudyShelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyShelf',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF), // Modern Indigo-Purple
          brightness: Brightness.light,
          surface: const Color(0xFFF5F7FA), // Light Grey-Blue background
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.black87),
        ),
        fontFamily: 'Roboto', // Default but explicit
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
