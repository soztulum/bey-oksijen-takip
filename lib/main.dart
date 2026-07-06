import 'package:flutter/material.dart';
import 'screens/ana_sayfa.dart';
import 'database/database_helper.dart';
import 'data/veriler.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await verileriYukle();

  runApp(const BeyOksijenApp());
}

Future<void> verileriYukle() async {
  final db = DatabaseHelper.instance;

  musteriler = await db.getMusteriler();
  islemler = await db.getIslemler();
  tupStoklari = await db.getTupStoklari();
  tupHareketleri = await db.getTupHareketleri();
  tahsilatlar = await db.getTahsilatlar();
  cariHareketler = await db.getCariHareketler();
  musteriTupTakip = await db.getMusteriTupTakip();
}

class BeyOksijenApp extends StatelessWidget {
  const BeyOksijenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bey Oksijen Takip',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,

        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.blue,
          primary: AppColors.blue,
          secondary: AppColors.green,
          surface: AppColors.card,
          error: AppColors.red,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),

        cardTheme: CardThemeData(
          color: AppColors.card,
          elevation: 0,
          shadowColor: AppColors.shadow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border, width: 0.7),
          ),
          margin: const EdgeInsets.symmetric(vertical: 8),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.blue, width: 1.4),
          ),
          labelStyle: const TextStyle(color: AppColors.textGrey),
          prefixIconColor: AppColors.blue,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.blue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.blue,
          unselectedItemColor: AppColors.textGrey,
          type: BottomNavigationBarType.fixed,
          elevation: 15,
        ),
      ),
      home: const AnaSayfa(),
    );
  }
}
