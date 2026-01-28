# Flutter 订阅界面 iOS 对齐实现说明

## 更新日期
2026-01-28

## 实现的功能

### 1. 网页支付集成
- 添加了 `url_launcher` 依赖用于打开外部浏览器支付
- 新用户订阅调用 `POST /payment/create-recurring-plan`
- 付费用户更改计划调用 `POST /subscription/change-plan`
- 支付完成后自动刷新订阅状态

### 2. 下拉刷新功能
- 使用 `CupertinoSliverRefreshControl` 实现原生下拉刷新体验
- 刷新时只更新当前订阅状态（`fetchCurrentSubscription`），不重新获取计划信息
- 防止重复刷新（`_isRefreshing` 标志）

### 3. 订阅状态管理
#### 状态字段
- `_currentPlanType`: 当前订阅类型（future/pro/premium）
- `_currentBillingCycle`: 当前计费周期（monthly/yearly）
- `_isBasicUser`: 是否为基础用户
- `_pendingChange`: 待生效的变更（升级/降级/取消）
- `_currentSubscriptionEndDate`: 当前订阅到期时间

#### 状态逻辑
- 从 `/subscription/current` API 获取订阅状态
- 判断是否有待生效的变更（`_isPendingEffective`）
- 根据状态自动选中对应的计划和周期

### 4. 按钮状态显示
根据不同状态显示不同按钮文案和行为：

| 用户状态 | 待生效变更 | 按钮文案 | 点击行为 |
|---------|----------|---------|---------|
| 基础用户 | 无 | "立即订阅" | 创建订阅 → 打开支付 |
| 付费用户 | 无 | "更改订阅" | 更改计划 → 打开支付或直接生效 |
| 付费用户 | 取消订阅待生效 | "重新订阅" | 调用重新订阅 API |
| 付费用户 | 其他变更待生效 | "等待更新中" | 刷新状态 |

### 5. 取消订阅功能
- 只有付费用户且无待生效的取消时显示"取消订阅"按钮
- 点击后显示确认对话框
- 确认后调用 `/subscription/cancel` API
- 成功后刷新状态，按钮变为"重新订阅"

### 6. 重新订阅功能
- 当用户取消订阅后（pending cancel），主按钮变为"重新订阅"
- 点击后调用 `/subscription/resubscribe` API
- 成功后刷新状态，恢复订阅

### 7. 边框问题修复
原问题：选中卡片的边框右侧显示异常

修复方案：
- 移除了 Stack + Positioned.fill 的冗余渐变层
- 改为外层容器使用 padding + gradient，内层容器使用深色背景
- 未选中状态使用单层容器 + border
- 完全对齐 iOS 的实现方式

## 文件变更

### 新增文件
- `lib/features/my/ui/subscription_page_v2.dart`: 完整的新版订阅页面实现

### 修改文件
1. `pubspec.yaml`: 添加 `url_launcher: ^6.3.1` 依赖
2. `lib/features/my/ui/subscription_page.dart`: 更新导入语句，添加必要依赖

### 已有的服务
- `lib/features/my/services/user_service.dart`: 已实现 `cancelSubscription()` 和 `resubscribe()` 方法
- `lib/core/networking/api.dart`: 已定义所有需要的 API 端点

## 使用方式

### 方式一：使用新版页面（推荐）
```dart
import 'package:q_chat_flutter/features/my/ui/subscription_page_v2.dart';

// 导航到订阅页面
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const SubscriptionPageV2()),
);
```

### 方式二：更新现有页面
将 `subscription_page_v2.dart` 的内容替换到 `subscription_page.dart`。

## API 对齐说明

### iOS 端 API
- `POST /payment/create-recurring-plan`: 创建订阅
- `POST /subscription/change-plan`: 更改计划
- `POST /subscription/current`: 获取当前订阅
- `POST /subscription/cancel`: 取消订阅
- `POST /subscription/resubscribe`: 重新订阅
- `GET /common/get-plan-infos`: 获取计划信息

### Flutter 端实现
所有 API 在 `Api` 类中已定义，通过 `ApiClient.shared` 调用。

## 测试建议

1. **新用户订阅流程**
   - 验证"立即订阅"按钮显示
   - 点击后打开支付页面
   - 支付完成后状态更新

2. **付费用户更改计划**
   - 验证"更改订阅"按钮显示
   - 升级/降级后状态正确
   - 待生效的变更正确显示

3. **取消订阅流程**
   - 点击"取消订阅"显示确认对话框
   - 确认后按钮变为"重新订阅"
   - 重新订阅后恢复原状态

4. **下拉刷新**
   - 下拉时显示刷新指示器
   - 刷新完成后状态更新
   - 防止重复刷新

5. **边框显示**
   - 选中卡片显示渐变边框
   - 未选中卡片显示半透明白色边框
   - 切换时动画流畅

## 注意事项

1. **网页支付体验**：使用 `LaunchMode.externalApplication` 在外部浏览器打开，用户完成支付后需要手动返回 App

2. **支付状态检测**：目前通过延迟刷新方式检测支付完成，可考虑添加 webhook 或轮询机制

3. **错误处理**：所有网络请求都包含 try-catch，失败时显示 SnackBar 提示

4. **本地化**：部分新增文案（如"重新订阅"、"等待更新中"）需要添加到 l10n 文件中

## 待优化项

1. 添加本地化字符串到 `lib/l10n/app_*.arb` 文件
2. 考虑添加支付完成的回调机制（Deep Link 或 Universal Link）
3. 优化加载状态显示（使用自定义 Loading 组件）
4. 添加更详细的错误提示（区分网络错误、服务器错误等）
5. 添加订阅历史记录页面

## 参考文档

- iOS 实现：`q-chat-iOS/q-chat-iOS/Features/Subscription/SubscriptionPlansViewController.swift`
- API 文档：`doc/MOBILE_API_DOCUMENTATION.md`
- 支付 SDK：`q-chat-iOS/PaymentSDK/PaymentSDK.swift`
