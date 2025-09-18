import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:el/home_page.dart';
import 'package:el/auth_page.dart';
import 'package:el/theme_notifier.dart';
import 'package:provider/provider.dart';
import 'package:el/splash_page.dart'; // تم استيراد صفحة الترحيب الجديدة

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeNotifier(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color primaryColor = Color(0xFF56337C);
  static const Color secondaryColor = Color(0xFFFCF9FF);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeNotifier>(
      builder: (context, themeNotifier, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'تطبيق مشغل تفصيل',
          theme: themeNotifier.isDarkMode
              ? ThemeData.dark().copyWith(
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey[900],
            ),
            textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
          )
              : ThemeData.light().copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              primary: primaryColor,
              onPrimary: Colors.white,
              secondary: secondaryColor,
            ),
            useMaterial3: true,
            textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Cairo'),

            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: secondaryColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryColor, width: 2),
              ),
              floatingLabelBehavior: FloatingLabelBehavior.auto,
            ),

            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
            ),
          ),
          // تم استبدال StreamBuilder بـ SplashPage
          home: const SplashPage(),
        );
      },
    );
  }
}