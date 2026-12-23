import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';
import 'package:lean_bmi_calc/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bgPrimary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.periwinkleStart,
        surface: AppColors.surfacePure,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.charcoal,
        elevation: 0,
      ),
    );

    return MaterialApp(
      title: 'Lean',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme),
      ),
      home: const SplashScreen(),
    );
  }
}
