import 'package:flutter/material.dart';
import 'login.dart';
import 'cart_page.dart';   // ← 新增导入

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'form_cart',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/cart': (context) => const CartPage(),   // ← 占位页换成真页面
      },
    );
  }
}