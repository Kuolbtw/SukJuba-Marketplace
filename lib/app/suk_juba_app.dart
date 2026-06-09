import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/splash_screen.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import 'app_colors.dart';

class SukJubaApp extends StatefulWidget {
  const SukJubaApp({super.key});

  @override
  State<SukJubaApp> createState() => _SukJubaAppState();
}

class _SukJubaAppState extends State<SukJubaApp> {
  final AppState state = AppState();

  @override
  void initState() {
    super.initState();
    state.addListener(_refresh);
    state.startRealtimeListings();
  }

  @override
  void dispose() {
    state.removeListener(_refresh);
    state.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'SukJuba',
        debugShowCheckedModeBanner: false,
        themeMode: state.themeMode,
        theme: ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            secondary: AppColors.accent,
            surface: AppColors.background,
          ),
          scaffoldBackgroundColor: AppColors.background,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.ink,
            centerTitle: false,
            elevation: 0,
          ),
          cardColor: Colors.white,
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: AppColors.primarySoft,
            labelTextStyle: WidgetStateProperty.all(
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
          textTheme: GoogleFonts.interTextTheme(),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.dark,
            primary: AppColors.primary,
          ),
          scaffoldBackgroundColor: const Color(0xFF071C14),
          cardColor: const Color(0xFF0D2B20),
          dialogTheme: const DialogThemeData(
            backgroundColor: Color(0xFF0D2B20),
          ),
          textTheme: GoogleFonts.interTextTheme(
            ThemeData(brightness: Brightness.dark).textTheme,
          ),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
