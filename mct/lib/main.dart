import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'views/main_screen.dart';
import 'providers/tracker_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TrackerProvider(),
      child: MaterialApp(
        title: 'MCT',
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
          // Enhance button themes for better touch targets and interactivity
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              animationDuration: const Duration(milliseconds: 200),
            ),
          ),
          // Improve card theme
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
          ),
        ),
        home: const MainScreen(),
      ),
    );
  }
}
