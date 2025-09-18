import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:el/home_page.dart';
import 'package:el/auth_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  // تم تحديث الألوان لتكون الألوان الأرجوانية الجديدة
  static const Color primaryColor = Color(0xFF56337C);
  static const Color secondaryColor = Color(0xFFFCF9FF); // هذا اللون لم يعد يستخدم للخلفية مباشرة

  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() {
    // ننتظر ثانيتين قبل الانتقال للشاشة التالية
    Future.delayed(const Duration(seconds: 2), () {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // إذا كان المستخدم مسجلاً، نذهب إلى الصفحة الرئيسية مباشرةً
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      } else {
        // إذا لم يكن مسجلاً، نذهب إلى شاشة التسجيل
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AuthPage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // لون الخلفية أصبح أبيض
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // صورة الماكينة
            Image.asset(
              'assets/sewing_machine.png', // تأكد من وجود الصورة بهذا المسار
              width: 250,
              height: 250,
            ),
            const SizedBox(height: 20),
            // النص المطلوب باللون 0xFF56337C
            const Text(
              'تفاصيلك تهمنا!',
              style: TextStyle(
                color: primaryColor, // استخدام اللون الأرجواني المحدد
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}