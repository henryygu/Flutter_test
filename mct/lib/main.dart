import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/tracker_provider.dart';
import 'views/main_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TrackerProvider(),
      child: const MCTApp(),
    ),
  );
}

class MCTApp extends StatelessWidget {
  const MCTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MCT - Cycle Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE8A0BF), // Soft dusty rose
          primary: const Color(0xFFE8A0BF),
          secondary: const Color(0xFFBA94D1),
          surface: const Color(0xFFFFF5F5),
        ),
        textTheme: GoogleFonts.outfitTextTheme(Theme.of(context).textTheme),
        scaffoldBackgroundColor: const Color(0xFFFFF5F5),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: GoogleFonts.outfit(
            color: const Color(0xFF424242),
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: const IconThemeData(color: Color(0xFF424242)),
        ),
      ),
      home: const MainScreen(),
    );
  }
}
