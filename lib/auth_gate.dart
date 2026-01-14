// Vị trí: lib/auth_gate.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'features/authentication/presentation/screens/login_screen.dart';
import 'features/learning/presentation/screens/home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Lắng nghe sự thay đổi trạng thái xác thực
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Nếu chưa có dữ liệu, hiển thị màn hình loading
        if (!snapshot.hasData) {
          return const LoginScreen();
        }
        // Nếu có dữ liệu (người dùng đã đăng nhập), hiển thị màn hình chính
        return const HomeScreen();
      },
    );
  }
}
