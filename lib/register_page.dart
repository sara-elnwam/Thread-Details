import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // متغير لتتبع حالة إخفاء النص
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // خلفية بيضاء
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // لوجو التطبيق
              Image.asset(
                'assets/logo.png', // تأكدي من أن اسم الصورة هو logo.png
                height: 150,
              ),
              const SizedBox(height: 48.0),

              const Text(
                'تسجيل الدخول',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D47A1), // لون أزرق غامق
                ),
              ),
              const SizedBox(height: 24.0),

              // حقل البريد الإلكتروني
              TextField(
                decoration: InputDecoration(
                  hintText: 'البريد الإلكتروني',
                  prefixIcon: const Icon(Icons.email, color: Color(0xFF0D47A1)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFE3F2FD), // لون أزرق فاتح
                ),
              ),
              const SizedBox(height: 16.0),

              // حقل كلمة المرور
              TextField(
                // استخدام المتغير لتحديد ما إذا كان النص مخفيًا
                obscureText: !_isPasswordVisible,
                decoration: InputDecoration(
                  hintText: 'كلمة المرور',
                  prefixIcon: const Icon(Icons.lock, color: Color(0xFF0D47A1)),
                  // إضافة زر "العين"
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      color: const Color(0xFF0D47A1),
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFE3F2FD), // لون أزرق فاتح
                ),
              ),
              const SizedBox(height: 24.0),

              // زر تسجيل الدخول
              ElevatedButton(
                onPressed: () {
                  // هنا سنضيف كود تسجيل الدخول الفعلي لاحقاً
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D47A1), // لون أزرق غامق
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'تسجيل الدخول',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16.0),

              // نص "Don't have an account"
              TextButton(
                onPressed: () {
                  // هنا سنضيف كود الانتقال لصفحة إنشاء حساب لاحقاً
                },
                child: const Text(
                  'ليس لديك حساب؟',
                  style: TextStyle(
                    color: Color(0xFF0D47A1), // لون أزرق غامق
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}