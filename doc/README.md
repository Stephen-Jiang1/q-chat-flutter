# q_chat_flutter

A new Flutter project.

## 更新日志

### 2026-01-15 首页卡片折叠动画像素级对齐（对齐 iOS）

- 新增通用折叠动画组件：`lib/features/home/ui/widgets/animated_collapse.dart`（0.25s / easeInOut，高度从 1 动画到 0，避免直接插拔 widget 导致跳变）
- `TechnicalIndicatorCard` / `SupportResistanceCard`：折叠由条件渲染改为动画折叠，chevron 改为旋转动画并固定 `24x24` 命中区域
- 统一卡片外边距：两张卡片增加 `EdgeInsets.all(8)`，与 feed 里的其他卡片风格对齐
- 验证：已通过 `flutter build ios --no-codesign`

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
