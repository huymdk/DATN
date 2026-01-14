import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_gate.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Định nghĩa các màu sắc chủ đạo để dễ dàng thay đổi
    const Color primaryColor = Color(0xFF00796B); // Một màu xanh teal đậm
    const Color accentColor = Color(0xFFFFC107); // Một màu vàng hổ phách

    return MaterialApp(
      title: 'E-Learning App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // === CÀI ĐẶT CHUNG ===
        useMaterial3: true,
        fontFamily: 'Poppins', // Áp dụng font chữ Poppins cho toàn bộ ứng dụng
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: accentColor,
          background: const Color(0xFFF5F5F5), // Màu nền chung
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5), // Màu nền cho các màn hình

        // === TÙY CHỈNH CÁC WIDGET CỤ THỂ ===
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, // AppBar trong suốt để nền đi qua
          foregroundColor: primaryColor, // Màu chữ và icon trên AppBar
          elevation: 0, // Không có đổ bóng
          centerTitle: true,
          iconTheme: IconThemeData(color: primaryColor),
          titleTextStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30), // Nút bo tròn
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),

        cardTheme: CardTheme(
          elevation: 0, // Dùng box shadow thay cho elevation
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(vertical: 8),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none, // Không có viền mặc định
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
          labelStyle: const TextStyle(color: Colors.grey),
          prefixIconColor: Colors.grey,
        ),

        listTileTheme: ListTileThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}