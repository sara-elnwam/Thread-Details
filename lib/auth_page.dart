import 'package:flutter/material.dart';
import 'package:el/login_page.dart';
import 'package:el/signup_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  // متغير للتحكم في عرض صفحة الدخول أو التسجيل
  bool showLoginPage = true;

  // دالة للتبديل بين الصفحات
  void toggleView() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showLoginPage) {
      return LoginPage(showRegisterPage: toggleView);
    } else {
      return SignUpPage(showLoginPage: toggleView);
    }
  }
}