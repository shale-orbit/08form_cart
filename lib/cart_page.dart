import 'package:flutter/material.dart';

// 状态提升：_selected 上提到最近公共父级 CartPage，
// 商品卡与底部汇总条经构造参数共享同一份数据
class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const goods = [
    ('b1', '可乐', 3.5),
    ('b2', '薯片', 6.0),
    ('b3', '面包', 5.5),
    ('b4', '酸奶', 8.0),
  ];

  final List<String> _selected = []; // 提升到公共父级的状态

  void _toggle(String id) {
    setState(() {
      _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('购物车')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text('登录账号：${ModalRoute.of(context)?.settings.arguments ?? ''}'),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: goods.length,
              itemBuilder: (context, i) {
                final g = goods[i];
                // 商品卡：入参 = 数据 + 回调上报
                return ListTile(
                  title: Text(g.$1),
                  subtitle: Text('¥${g.$3}'),
                  trailing: TextButton(
                    onPressed: () => _toggle(g.$1),
                    child: Text(_selected.contains(g.$1) ? '已选' : '加入'),
                  ),
                );
              },
            ),
          ),
          // 底部汇总条：读同一份提升状态
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('已选 ${_selected.length} 件'),
                Text('合计 ¥${_selected.fold(0.0, (sum, id) => sum + goods.firstWhere((g) => g.$1 == id).$3).toStringAsFixed(1)}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}