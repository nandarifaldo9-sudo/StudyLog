import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/catatan_repository.dart';
import 'data/database_helper.dart';
import 'screens/home_shell.dart';
import 'theme/desain.dart';
import 'viewmodels/catatan_view_model.dart';
import 'viewmodels/favorit_view_model.dart';
import 'viewmodels/jadwal_view_model.dart';
import 'viewmodels/profil_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudyLogApp());
}

class StudyLogApp extends StatelessWidget {
  /// [now] bisa diganti saat pengujian agar hari/jam bisa diatur.
  final DateTime Function()? now;

  /// [repository] bisa diganti saat pengujian (mis. versi memori).
  /// Jika kosong, dipakai SQLite.
  final CatatanRepository? repository;

  const StudyLogApp({super.key, this.now, this.repository});

  @override
  Widget build(BuildContext context) {
    final dasarTeks = ThemeData(useMaterial3: true).textTheme.apply(
      fontFamily: Desain.sans,
      bodyColor: Desain.teks,
      displayColor: Desain.teks,
    );
    final teks = dasarTeks.copyWith(
      headlineSmall: dasarTeks.headlineSmall?.copyWith(
        fontFamily: Desain.serif,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      titleLarge: dasarTeks.titleLarge?.copyWith(
        fontFamily: Desain.serif,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      titleMedium: dasarTeks.titleMedium?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: dasarTeks.bodyLarge?.copyWith(fontSize: 17, height: 1.5),
      bodyMedium: dasarTeks.bodyMedium?.copyWith(fontSize: 15, height: 1.35),
      bodySmall: dasarTeks.bodySmall?.copyWith(fontSize: 13, height: 1.3),
      labelLarge: dasarTeks.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
    final tema = ThemeData(
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: Desain.utama,
            surface: Desain.permukaan,
          ).copyWith(
            primary: Desain.utama,
            onPrimary: Colors.white,
            primaryContainer: Desain.utamaLembut,
            onPrimaryContainer: Desain.utama,
            secondary: Desain.sekunder,
            onSecondary: Colors.white,
            surface: Desain.permukaan,
            onSurface: Desain.teks,
            error: Desain.galat,
          ),
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      textTheme: teks,
      scaffoldBackgroundColor: Desain.latar,
      appBarTheme: const AppBarTheme(
        backgroundColor: Desain.latar,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Desain.utama),
        titleTextStyle: TextStyle(
          fontFamily: Desain.serif,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: Desain.utama,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Desain.permukaan,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
          side: const BorderSide(color: Desain.garis),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Desain.permukaan,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
          borderSide: const BorderSide(color: Desain.garis),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
          borderSide: const BorderSide(color: Desain.garis),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
          borderSide: const BorderSide(color: Desain.utama, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
          borderSide: const BorderSide(color: Desain.galat),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
          borderSide: const BorderSide(color: Desain.galat, width: 1.5),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Desain.garis,
        thickness: 1,
        space: 20,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Desain.radius),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Desain.radius),
          ),
          side: const BorderSide(color: Desain.garis),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Desain.radius),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Desain.utama,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Desain.permukaan,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Desain.radius),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Desain.permukaan,
        surfaceTintColor: Colors.transparent,
        height: 68,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? Desain.utama
                : Desain.teksRedup,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? Desain.utama : Desain.teksRedup,
          );
        }),
      ),
    );
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CatatanViewModel(
            repository ?? SqliteCatatanRepository(DatabaseHelper.instance),
          )..muat(),
        ),
        ChangeNotifierProvider(create: (_) => JadwalViewModel()..muat()),
        ChangeNotifierProvider(create: (_) => ProfilViewModel()..muat()),
        ChangeNotifierProvider(create: (_) => FavoritViewModel()..muat()),
      ],
      child: MaterialApp(
        title: 'StudyLog',
        debugShowCheckedModeBanner: false,
        theme: tema,
        home: HomeShell(now: now),
      ),
    );
  }
}
