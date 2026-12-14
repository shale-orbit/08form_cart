import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_model.dart';

// 步骤三：购物车数据全部来自顶层 Provider 注入的 CartModel
// 页面自身不再持有可变状态，因此可以从 StatefulWidget 降级为 StatelessWidget
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  static const goods = [
    ('b1', '可乐', 3.5),
    ('b2', '薯片', 6.0),
    ('b3', '面包', 5.5),
    ('b4', '酸奶', 8.0),
  ];

  @override
  Widget build(BuildContext context) {
    // 学号来自登录页 pushNamed 时的 arguments
    final sid = ModalRoute.of(context)?.settings.arguments as String?;

    return Scaffold(
      appBar: AppBar(
        title: const Text('购物车'),
        actions: [
          IconButton(
            tooltip: '状态提升版对照（任务二）',
            icon: const Icon(Icons.compare_arrows),
            onPressed: () => Navigator.pushNamed(context, '/cart-lifted'),
          ),
          const CartBadge(), // 全局购物车角标：跨页共享的可视证据
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(sid == null ? '未从登录页进入（缺少学号）' : '登录账号：$sid'),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: goods.length,
              itemBuilder: (context, i) => GoodsTile(
                id: goods[i].$1,
                name: goods[i].$2,
                price: goods[i].$3,
              ),
            ),
          ),
          const CartSummary(), // 底部汇总条
        ],
      ),
    );
  }
}

/// 商品卡：各自的 watch 自己的选中态，只有被点的那一张卡重建
class GoodsTile extends StatelessWidget {
  const GoodsTile({
    super.key,
    required this.id,
    required this.name,
    required this.price,
  });

  final String id;
  final String name;
  final double price;

  @override
  Widget build(BuildContext context) {
    // 界面读数据：watch，模型 notifyListeners 后自动重建
    final cart = context.watch<CartModel>();
    final picked = cart.has(id);
    final fav = cart.isFavorite(id);

    return GestureDetector(
      // 长按：从购物车删除该商品
      onLongPress: () {
        final messenger = ScaffoldMessenger.of(context);
        if (!cart.has(id)) {
          messenger.showSnackBar(
            SnackBar(
              content: Text('$name 还未加入购物车'),
              duration: const Duration(seconds: 1),
            ),
          );
          return;
        }
        context.read<CartModel>().remove(id); // 动作：read
        messenger.showSnackBar(
          SnackBar(
            content: Text('已从购物车移除 $name'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      // 双击：收藏 / 取消收藏
      onDoubleTap: () {
        context.read<CartModel>().toggleFavorite(id); // 动作：read
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(fav ? '已取消收藏 $name' : '已收藏 $name'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      // 让整行（含空白区）都进入命中测试，避免"点在图标周围没反应"
      behavior: HitTestBehavior.opaque,
      child: ListTile(
        leading: Icon(
          fav ? Icons.star : Icons.star_border,
          color: fav ? Colors.amber : Colors.grey,
        ),
        title: Text(name),
        subtitle: Text('¥$price'),
        trailing: TextButton(
          // 动作回调：read，只调用一次，不订阅
          onPressed: () => context.read<CartModel>().add(id),
          child: Text(picked ? '已选' : '加入'),
        ),
      ),
    );
  }
}

/// 底部汇总条：watch 总价
class CartSummary extends StatelessWidget {
  const CartSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('已选 ${cart.count} 件'),
          Text('合计 ¥${cart.total.toStringAsFixed(1)}'),
        ],
      ),
    );
  }
}

/// AppBar 全局角标：跨页共享状态的可视证据
class CartBadge extends StatelessWidget {
  const CartBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartModel>().count;

    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Center(
        child: Badge(
          label: Text('$count'),
          isLabelVisible: count > 0,
          child: const Icon(Icons.shopping_cart),
        ),
      ),
    );
  }
}
