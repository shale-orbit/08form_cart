import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_model.dart';
import 'cart_page.dart';
import 'cart_lifted_page.dart';
import 'login.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CartModel(), // 三件套之二：顶层注入
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'form_cart',
      debugShowCheckedModeBanner: false, // 关掉右上角 DEBUG 水印，避免遮挡 AppBar 角标
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange)),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/cart': (context) => const CartPage(),
        '/cart-lifted': (context) => const CartLiftedPage(), // 任务二对照页
      },
    );
  }
}