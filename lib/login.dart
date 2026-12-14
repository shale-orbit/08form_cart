import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _pwdController = TextEditingController();
  bool _canSubmit = false; // 控制按钮禁用

  @override
  void initState() {
    super.initState();
    // 输入变化即刷新按钮可用状态（"未通过禁提交"）
    _idController.addListener(_refreshBtn);
    _pwdController.addListener(_refreshBtn);
  }

  void _refreshBtn() => setState(() {
        // 按钮可用条件与 validator 保持同一套规则，避免"能点但提交被拦"
        _canSubmit =
            RegExp(r'^\d{10}$').hasMatch(_idController.text.trim()) &&
                _pwdController.text.length >= 6 &&
                RegExp(r'(?=.*[A-Za-z])(?=.*\d)')
                    .hasMatch(_pwdController.text);
      });

  @override
  void dispose() {
    _idController.dispose();
    _pwdController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      // 校验通过：命名路由跳转，传学号
      Navigator.pushNamed(context, '/cart',
          arguments: _idController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('登录')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              TextFormField(
                controller: _idController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '学号',
                  hintText: '10位数字',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '学号不能为空'; // 必填
                  if (v.trim().length != 10) return '学号应为10位'; // 长度
                  if (!RegExp(r'^\d{10}$').hasMatch(v.trim())) {
                    return '学号须为10位纯数字'; // 格式（正则）
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pwdController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '密码',
                  hintText: '不少于6位',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return '密码不能为空'; // 必填
                  if (v.length < 6) return '密码不少于6位'; // 长度
                  if (!RegExp(r'(?=.*[A-Za-z])(?=.*\d)').hasMatch(v)) {
                    return '密码须同时包含字母和数字'; // 格式（正则）
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _canSubmit ? _submit : null, // 未通过则禁用
                child: const Text('提交'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}