import 'package:flutter/foundation.dart';

class CartModel extends ChangeNotifier {
  final List<String> _items = [];
  final Set<String> _favorites = {};

  int get count => _items.length;

  // 与购物车页商品表价格对应（演示用，真实项目应从商品数据源取）
  static const _prices = {'b1': 3.5, 'b2': 6.0, 'b3': 5.5, 'b4': 8.0};

  double get total => _items.fold(0.0, (sum, id) => sum + (_prices[id] ?? 0));

  /// 该商品是否已在购物车中
  bool has(String id) => _items.contains(id);

  /// 该商品是否已收藏（双击手势）
  bool isFavorite(String id) => _favorites.contains(id);

  void add(String id) {
    _items.add(id);
    notifyListeners(); // 关键：变化必须广播，否则 watch 的人永远等不到通知（EX13 病根）
  }

  /// 长按删除：按 id 移除第一件
  void remove(String id) {
    if (_items.remove(id)) notifyListeners();
  }

  /// 双击收藏：在收藏与取消之间切换
  void toggleFavorite(String id) {
    _favorites.contains(id)
        ? _favorites.remove(id)
        : _favorites.add(id);
    notifyListeners();
  }
}
