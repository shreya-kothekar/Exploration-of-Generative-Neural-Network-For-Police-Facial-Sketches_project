import 'package:ai_face_sketch/data/user_shared_prefs.dart';
import 'package:ai_face_sketch/models/UserModel.dart';
import 'package:ai_face_sketch/screen/audio_text_screen.dart';
import 'package:ai_face_sketch/screen/home_screen.dart';
import 'package:ai_face_sketch/screen/main_navigation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'utils/app_colors.dart';
import 'controllers/theme_controller.dart';
import 'screen/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // 👈 Required before any plugin initialization
  await GetStorage.init();
  Get.put(
    ThemeController(),
  ); // 👈 Initialize GetStorage after ensuring Flutter bindings
  final user = await UserSharedPrefs.get();

  runApp( MyApp(user: user,));
}

class MyApp extends StatelessWidget {
  UserModel? user;
   MyApp({super.key,required this.user});

  @override
  Widget build(BuildContext context) {
    // Initialize theme controller

    return Obx(() {
      final isDarkMode = ThemeController.to.isDarkMode;
      return GetMaterialApp(
        title: 'My App',
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: user == null ? WelcomeScreen() : MainNavigation(),
      );
    });
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      primarySwatch: Colors.orange,
      primaryColor: AppColors.primaryOrange,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryOrange,
        brightness: Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.backgroundWhite,
        foregroundColor: AppColors.getTextPrimary(false),
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryOrange,
          foregroundColor: AppColors.backgroundWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.getTextLight(false)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryOrange, width: 2),
        ),
        filled: true,
        fillColor: AppColors.getSurfaceColor(false),
      ),
      cardTheme: CardThemeData(
        color: AppColors.getCardColor(false),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      primarySwatch: Colors.orange,
      primaryColor: AppColors.primaryOrange,
      scaffoldBackgroundColor: AppColors.getBackgroundColor(true),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryOrange,
        brightness: Brightness.dark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.getCardColor(true),
        foregroundColor: AppColors.getTextPrimary(true),
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryOrange,
          foregroundColor: AppColors.backgroundWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.getTextLight(true)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryOrange, width: 2),
        ),
        filled: true,
        fillColor: AppColors.getSurfaceColor(true),
      ),
      cardTheme: CardThemeData(
        color: AppColors.getCardColor(true),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
