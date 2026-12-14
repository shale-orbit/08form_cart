import 'package:flutter/material.dart';
import 'login.dart';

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
      // 用命名路由，登录页成功后 pushNamed('/cart') 才不会报错
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/cart': (context) => const CartPlaceholderPage(),
      },
    );
  }
}

/// 步骤一临时占位页：步骤二会换成真正的购物车页
class CartPlaceholderPage extends StatelessWidget {
  const CartPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sid = ModalRoute.of(context)?.settings.arguments;
    return Scaffold(
      appBar: AppBar(title: const Text('购物车')),
      body: Center(child: Text('学号：$sid\n（购物车页待步骤二实现）')),
    );
  }
}