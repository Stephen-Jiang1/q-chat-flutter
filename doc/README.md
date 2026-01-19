# q_chat_flutter

A new Flutter project.

## 更新日志

### 2026-01-16 SSE 事件处理 Mixin 提取 + 卡片 UI 优化

#### 架构优化：SSE 事件处理逻辑模块化
- **新文件**：`lib/features/home/ui/mixins/sse_event_handler_mixin.dart`（409 行）
- **功能提取**：将 `home_page.dart` 中的 SSE 事件解析、状态管理逻辑移到 mixin
- **减少代码量**：`home_page.dart` 从 1625 行 → **1338 行**（减少 287 行，-17.7%）
- **提高可复用性**：SSE 事件处理逻辑可在其他页面（如 Web 聊天页面）中复用

##### Mixin 包含的功能模块
1. **状态管理**：
   - 事件去重：`processedEventIds`
   - 图表待处理：`pendingChartSymbol`
   - 技术指标待处理：`pendingIndicatorKeys`、`pendingIndicatorGroups` 等
   - 支撑阻力待处理：`pendingSupportResistance`
   - 策略待处理：`pendingStrategyJson`

2. **事件处理方法**：
   - `handlePriceChartEvent()` - 处理价格图表
   - `handleTechnicalIndicatorEvent()` - 处理技术指标
   - `handleSupportResistanceEvent()` - 处理支撑阻力
   - `handleStrategyInfoEvent()` - 处理策略信息

3. **工具函数**（顶级函数导出）：
   - `normalizeSymbolForApi()` / `normalizeExchange()` - API 参数规范化
   - `decodeJsonMap()` / `parseTechnicalIndicator()` - JSON 解析
   - `parseSupportResistance()` / `mergeSupportResistance()` - 支阻数据处理
   - `toDouble()` / `toInt()` - 类型转换

#### Technical Indicator 卡片 UI 修复
- **问题**：固定 160px 高度导致内容溢出（"BOTTOM OVERFLOWED BY 37 PIXELS"）
- **解决**：
  - 移除固定高度 `SizedBox`
  - 改用 `IntrinsicHeight` 自适应内容高度
  - `_IndicatorColumn` 使用 `mainAxisSize: MainAxisSize.min`
  - 添加分隔线视图（对齐 iOS 风格）
  - 内容居中对齐（`crossAxisAlignment: CrossAxisAlignment.center`）

#### Loading 气泡动效修复
- **问题**：原实现使用 `Stream.periodic` + `late final` 可能导致动画不正确
- **解决**：
  - 改用标准 `Timer.periodic` 实现
  - 初始值 `_dotCount = 1`（显示 1 个点）
  - 每 400ms 循环：1 → 2 → 3 → 1（对齐 iOS `LoadingBubbleView`）
  - `dispose()` 正确取消 Timer

#### 代码质量
- 已通过 `flutter analyze` 检查（仅 info 级信息提示）
- 已通过 `flutter build ios --no-codesign` 构建验证

### 2026-01-16 图表缩放、多语言、Plan气泡优化

#### 图表功能增强
- **库升级**：fl_chart `0.68.0` → `1.1.1`，支持内置缩放
- **双指缩放**：启用 `FlTransformationConfig`，支持水平方向缩放（1x-5x）
- **横轴标签多语言**：支持中文、英文等多语言月份名称
  - 中文 (zh_Hans/zh_Hant_HK)：月份显示为中文（一月、二月等）
  - English (en)：月份显示为英文（Jan、Feb等）
  - 自动 fallback：不支持的 locale 使用英文格式

#### Plan气泡优化
- **字体调大**：14pt → 16pt（与 iOS 端 `rowValue` 字体一致）
- **显示/隐藏逻辑**：完全对齐 iOS 端
  - `plan` 事件：创建/更新气泡
  - `task_complete` 事件：标记任务完成（图标变绿）
  - `complete`/`message_end` 事件：**保留** plan 气泡（不移除）
  - 发送新消息时：重置 plan 状态

### 2026-01-16 首页UI全面对齐iOS

#### 图表卡片优化
- **标题本地化**：图表标题从股票代码改为完整描述（如 `AAPL 的近期价格数据`）
- **涨跌幅格式**：从 `-0.64% (-1.67)` 改为 `▼ -0.64%`（带箭头符号）
- **Y轴标签**：使用智能格式化（整数或1位小数），避免多位小数显示
- **X轴标签**：优化间隔为4个标签
- **去除边框**：移除图表白色边框
- **曲线改折线**：`isCurved: false` 更接近iOS风格

#### 流式输出停止功能
- 添加 `_isStreaming` 状态跟踪流式输出
- 流式输出时发送按钮变为**停止按钮**（红色方块）
- 点击可立即停止stream流

#### SSE事件处理修复
- 添加 `message_end` 事件处理（与 `complete` 相同逻辑）
- 确保图表、技术指标等结构化内容正确显示

#### 消息气泡优化
- AI回复气泡：移除Spacer，使用Align自然填充宽度
- Plan气泡：同步优化布局
- 行高从1.25调整为1.4

#### Plan消息顺序修复
- Plan气泡显示在用户消息之后、AI回复之前
- 实时更新任务完成状态（绿色勾 ✓）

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
