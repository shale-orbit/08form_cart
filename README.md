# form_cart

《移动软件应用开发》第 8 课（交互与状态管理）课堂案例：**登录表单校验 + 跨页共享购物车**。
覆盖手势与事件、`Form` 校验体系、状态管理三级跳（`setState` → 状态提升 → `Provider`）。

## 功能

### 登录页 `/login`

| 字段 | 校验规则 | 错误提示 |
| --- | --- | --- |
| 学号 | 必填 | 学号不能为空 |
| | 长度 = 10 | 学号应为10位 |
| | 正则 `^\d{10}$` | 学号须为10位纯数字 |
| 密码 | 必填 | 密码不能为空 |
| | 长度 ≥ 6 | 密码不少于6位 |
| | 正则 `(?=.*[A-Za-z])(?=.*\d)` | 密码须同时包含字母和数字 |

- `Form` + `GlobalKey<FormState>` + `TextFormField(validator:)` 三件套；
- `autovalidateMode: AutovalidateMode.onUserInteraction`，输入即出错误提示；
- 提交按钮的可用条件与 `validator` 完全一致，杜绝"能点但提交被拦"；
- 校验通过后 `pushNamed('/cart', arguments: 学号)` 跳转。

### 购物车页 `/cart`（Provider 版）

- 商品写死 4 件，可重复加购；
- 底部汇总条实时显示已选件数与合计金额；
- AppBar 右上角全局角标实时显示件数（跨页共享的可视证据）；
- **长按**商品行：从购物车移除一件；
- **双击**商品行：收藏 / 取消收藏（左侧星标变金色实心）。

### 购物车页 `/cart-lifted`（状态提升对照版）

与 Provider 版并存的教学对照页，用于说明"为什么最终不用状态提升"：

- 唯一可变状态提升到 `_CartLiftedPageState`，子组件全部无状态；
- 数据经构造入参向下传，动作经回调向上报，回调穿过 `Page → _GoodsCard → _ToggleButton` 三层（prop drilling）；
- 页面返回再进入后状态清零，对比 Provider 版的状态保留。

## 状态管理选型

| 状态 | 方案 | 理由 |
| --- | --- | --- |
| 登录表单输入、按钮可用态 | `setState` | 只在一个页面内使用，不跨组件共享 |
| 对照页的已选集合 | 状态提升 | 共享方只有父子两三个，层级浅，无依赖最直观 |
| 购物车件数 / 合计 / 收藏 | `Provider` + `ChangeNotifier` | 需要跨页面共享（AppBar 角标、返回后保留），且要消除层层回调 |

消费约定：**界面读数据用 `context.watch`，动作回调用 `context.read`**。

## 目录结构

```
lib/
├── main.dart              # 入口：顶层 ChangeNotifierProvider 注入 + 命名路由表
├── cart_model.dart        # CartModel(ChangeNotifier)：items / favorites / count / total / add / remove / toggleFavorite
├── login.dart             # 登录表单页（校验三件套）
├── cart_page.dart         # Provider 版购物车：GoodsTile / CartSummary / CartBadge
└── cart_lifted_page.dart  # 状态提升对照页（任务二）
```

## 运行

```bash
flutter pub get
flutter run -d chrome     # 或 flutter run -d windows / 真机
```

要求：Flutter SDK 3.x（Dart SDK `^3.13.3`），依赖 `provider ^6.1.6`。

## 验收清单

- [ ] 学号空 / 9 位 / 含字母 分别给出三种不同错误提示，且按钮为灰色不可点
- [ ] 密码纯字母 ≥6 位时提示"须同时包含字母和数字"
- [ ] 学号 `4520139687` + 密码 `abc123` 可提交并跳转，购物车页显示学号
- [ ] 加购 3 件：角标、底部件数、合计金额三者一致（¥15.0）
- [ ] 返回登录页再进入购物车，数量仍保留（状态在全局）
- [ ] 长按已加购商品 → 该商品移除，角标与合计同步减少
- [ ] 双击商品行 → 星标变金色并提示"已收藏"；再双击取消
- [ ] 点 AppBar 的 ⇄ 进入状态提升对照页，加入后返回再进 → 数量清零
- [ ] 把 `GoodsTile` 的 `watch` 临时改为 `read`，点加购该行文字不刷新（看完改回）
- [ ] `flutter analyze lib` 无 issue

## 扩展练习（选做）

演示站 `EX11~EX15` 五个病号的病根与修复方向：

| 案例 | 病根 | 修复方向 |
| --- | --- | --- |
| EX11 手势计数器 | `onTap` 与 `onDoubleTap` 同挂，单击需等双击判定窗口超时 | 二选一，或改用 `onTapUp` 时间戳判定 |
| EX12 点赞图标 | `Icon` 命中区域透明 | `behavior: HitTestBehavior.opaque` |
| EX13 购物车角标 | `add` 忘记 `notifyListeners()` | 补一行广播 |
| EX14 注册表单 | 用 `TextField` 而非 `TextFormField`，未包 `Form` | 换 `FormField` 家族 + `GlobalKey` |
| EX15 拖拽小球 | `onPanUpdate` 与 `onTap` 在手势竞技场冲突 | 改用 `onScaleUpdate` 或自定义识别器 |
