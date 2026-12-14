import 'package:flutter/material.dart';

// ============================================================
// 任务二：状态提升（Lifting State Up）对照版
// 与本工程 Provider 版 CartPage 并存的"改造前"写法，用于对比答辩：
//   1. _selected 从子组件上移到最近公共父级 _CartLiftedPageState
//   2. 数据经构造参数向下传（selected），动作经回调向上报（onToggle）
//   3. 层级一深，回调就要层层穿透 —— 这就是 prop drilling，
//      也是本作业最终选 Provider 的直接理由
// ============================================================
class CartLiftedPage extends StatefulWidget {
  const CartLiftedPage({super.key});
  @override
  State<CartLiftedPage> createState() => _CartLiftedPageState();
}

class _CartLiftedPageState extends State<CartLiftedPage> {
  static const goods = [
    ('b1', '可乐', 3.5),
    ('b2', '薯片', 6.0),
    ('b3', '面包', 5.5),
    ('b4', '酸奶', 8.0),
  ];

  // 【状态提升】唯一的一份可变状态放在公共父级，子组件都是无状态的
  final Set<String> _selected = {};

  void _toggle(String id) {
    setState(() {
      _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
    });
  }

  double get _total => goods
      .where((g) => _selected.contains(g.$1))
      .fold(0.0, (sum, g) => sum + g.$3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('购物车（状态提升版）')),
      body: Column(
        children: [
          // 子组件 1：底部/顶部汇总条，靠入参拿数据
          _SummaryBar(count: _selected.length, total: _total),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: goods.length,
              itemBuilder: (context, i) => _GoodsCard(
                id: goods[i].$1,
                name: goods[i].$2,
                price: goods[i].$3,
                selected: _selected.contains(goods[i].$1), // 数据向下
                onToggle: _toggle, // 回调向上
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              '本页状态只活在这个页面里：返回再进来会清零',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

/// 子组件 2：商品卡。自己不存状态，全靠入参 + 回调
class _GoodsCard extends StatelessWidget {
  const _GoodsCard({
    required this.id,
    required this.name,
    required this.price,
    required this.selected,
    required this.onToggle,
  });

  final String id;
  final String name;
  final double price;
  final bool selected;
  final void Function(String id) onToggle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(name),
      subtitle: Text('¥$price'),
      // 回调再往下传一层：这就是"回调链"在变长
      trailing: _ToggleButton(id: id, selected: selected, onToggle: onToggle),
    );
  }
}

/// 子组件 3：按钮。为了拿到动作，回调从最顶层一路传到这里（prop drilling）
class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.id,
    required this.selected,
    required this.onToggle,
  });

  final String id;
  final bool selected;
  final void Function(String id) onToggle;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => onToggle(id),
      child: Text(selected ? '已选' : '加入'),
    );
  }
}

/// 子组件 4：汇总条。纯展示，数据从父级入参来
class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.count, required this.total});

  final int count;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('已选 $count 件'),
          Text('合计 ¥${total.toStringAsFixed(1)}'),
        ],
      ),
    );
  }
}
