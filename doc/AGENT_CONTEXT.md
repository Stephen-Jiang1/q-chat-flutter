# q-chat Flutter：架构/模块/进度（给 Agent 的快速上下文）

更新时间：2026-01-13

> 目的：把 Flutter 端当前“架构、模块边界、关键入口、已完成/未完成事项、iOS 对齐约束与坑”记录下来，方便下次 Agent 直接接手而不需要重新考古。

## 1. 快速开始（验证环境/构建）

在 `q-chat-flutter/` 目录：

- 拉依赖：`flutter pub get`
- 静态分析：`flutter analyze`
- iOS 构建（无签名）：`flutter build ios --no-codesign`

> 约定：每次修改后都应至少跑 `flutter analyze` + `flutter build ios --no-codesign`。

## 2. 当前项目入口与导航方式

- App 入口：`lib/main.dart`
  - `home: LoginLandingPage()`
  - l10n：`AppLocalizations.delegate` + `supportedLocales: AppLocalizations.supportedLocales`

- 当前认证/注册页采用 `Navigator.push(MaterialPageRoute(...))` 串联（未引入路由框架）。

## 3. 模块划分（按目录）

### 3.1 核心网络层（Core/Networking）

- 端点定义：`lib/core/networking/api.dart`
  - 目标：与 iOS `Endpoint.swift` 的 case/路径保持“镜像式对齐”。
- HTTP 客户端：`lib/core/networking/api_client.dart`
  - `ApiClient.shared.request<T>`：
    - 自动拼 baseUrl（注意 `Uri.resolve` 的 trailing slash 处理）
    - requiresAuth 自动加 `Authorization: Bearer <token>`
    - 统一 401：清 token + 触发 `NetworkEvents.shared.emitUnauthorized()`
    - 500：若 `suppressGlobalError == false` 则 `emitServerError(...)`
  - `requestEnvelope<T>`：用于解析 `{ success, message, data }` 的 envelope（见 `api_envelope.dart`）

### 3.2 Auth 模块（features/auth）

- Service：`lib/features/auth/auth_service.dart`
  - `emailAuth(email)`：检查邮箱是否注册
  - `sendCode(email)` / `verifyCode(email, code)`：验证码
  - `register(email, password, firstName, lastName)`：注册
    - payload 已按 iOS `RegistrationService.register` 的默认字段形状对齐（包括 `country=HK`、`birthDate`、`experience` 等）。
  - `login(LoginRequest)`：成功后写入 `TokenManager`

- UI：
  - 登录入口页（全屏）：`lib/features/auth/ui/login_landing_page.dart`
    - 两态：`_AuthMode.emailOnly` / `_AuthMode.passwordRequired`
    - emailOnly：先 `emailAuth`，未注册则进入注册链路；已注册则进入密码输入态
    - passwordRequired：`login`
    - “Back to sign up” 会重置回 emailOnly（对齐 iOS 登录弹窗逻辑）
  - 验证邮箱：`lib/features/auth/ui/verify_email_page.dart`
    - `codeAlreadySent` 控制是否自动发送
    - 验证成功后进入 `CreatePasswordPage`
  - 注册链路：
    - `lib/features/auth/ui/register/create_password_page.dart`
    - `lib/features/auth/ui/register/fill_name_page.dart`
    - `lib/features/auth/ui/register/register_success_page.dart`

- 注册冷却计时：
  - `lib/features/auth/registration/verification_code_countdown_manager.dart`
    - 当前为“内存级”倒计时（Timer + endTimes map）
    - 说明：与 iOS 的持久化版本不同（iOS 会写 UserDefaults 并可恢复）。
    - TODO（如需更严格对齐）：引入持久化（SharedPreferences/secure storage）存 endTimestamp。
  - `lib/features/auth/registration/verification_countdown_key.dart`
    - 约束：register email 采用“设备级” cooldown key（切换 email 不可绕过）。

## 4. 本地化（gen-l10n）

- 配置：`l10n.yaml`
  - `arb-dir: lib/l10n`
  - `template-arb-file: app_en.arb`
  - `output-localization-file: app_localizations.dart`
  - `output-class: AppLocalizations`

- 文案文件：
  - `lib/l10n/app_en.arb`
  - `lib/l10n/app_zh.arb`（zh fallback）
  - `lib/l10n/app_zh_Hans.arb`
  - `lib/l10n/app_zh_Hant_HK.arb`

- 使用方式：`AppLocalizations.of(context)!`

## 5. iOS 视觉对齐（Auth 背景/网格/CTA/卡片）

### 5.1 通用 Auth UI 组件（Flutter）

统一抽在：`lib/features/auth/ui/widgets/auth_ui.dart`

- `AuthBackground`
  - 背景图：`assets/images/splash-landing.png`
  - 渐变 overlay（对齐 iOS `AppBackgroundGradient.applyAuthBackground`）：
    - `Color(0x61615CE8)` / `black` / `Color(0x520D85E3)`
    - stops：`[0.0, 0.60, 1.0]`
  - grid overlay（对齐 iOS `GridBackgroundView`）：
    - spacing 20
    - gridColor white alpha 0.06
    - lineWidth 0.5
    - overlayAlpha 默认 0.15

- `AuthPrimaryButton`
  - 三段渐变（对齐 iOS primary CTA）：
    - `#615CE8 → #A344FA → #FC595E`
    - stops：`[0.0, 0.58, 1.0]`
  - disabled opacity：0.35
  - height：56，radius：28

- `AuthInputPill`
  - 输入框容器：可配置 `height/radius/backgroundAlpha/borderAlpha`
  - 登录卡片中用于精确匹配 iOS 输入框容器（48 高、16 圆角、bg 0.06、border 0.18）

### 5.2 登录卡片对齐（LoginLandingPage）

- 文件：`lib/features/auth/ui/login_landing_page.dart`
- 已按 iOS LoginModal 的关键参数对齐：
  - card 背景：white 0.08 alpha 0.9（Flutter 用接近值 `Color.fromRGBO(20,20,20,0.90)`）
  - cornerRadius：24
  - border：white alpha 0.12
  - shadow：opacity 0.3 / blurRadius 20
  - input container：height 48 / radius 16 / bg 0.06 / border 0.18 / placeholder 0.35
  - 协议文案字号：11；link 色：`#6699FF`

### 5.3 注册成功页对齐（RegisterSuccessPage）

- 文件：`lib/features/auth/ui/register/register_success_page.dart`
- 布局对齐 iOS：top >= 80，icon 150，desc top 22，button bottom inset 60，height 56。
- 图标已使用 iOS 同款图片资源（见下方 assets）。

## 6. Assets 约定

- Flutter assets 声明：`pubspec.yaml`
  - 使用目录声明：
    - `assets/images/`
    - `assets/icons/`

- iOS 资源同步到 Flutter：
  - `assets/images/register_success.png`（1x）
  - `assets/images/2.0x/register_success.png`
  - `assets/images/3.0x/register_success.png`

## 7. 开发进度（到 2026-01-13）

### 已完成

- 登录/注册文案国际化：接入 Flutter 官方 gen-l10n，替换 auth 相关硬编码文案。
- 注册链路（对齐 iOS 流程）：
  - VerifyEmail（验证码）→ CreatePassword → FillName → RegisterSuccess
  - 注册成功后自动登录（在 FillName 中调用 `register` + `login`），再进入成功页。
- 认证 UI 完全对齐 iOS 的背景图 + 渐变 overlay + 网格 overlay + CTA 渐变。
- 登录入口页卡片样式对齐 iOS LoginModal（圆角/阴影/输入框容器/协议区域）。
- 注册成功页使用 iOS 同款 `register_success` 图片（已复制到 Flutter assets）。

### 已知差异 / TODO

- 注册验证码倒计时：Flutter 当前仅内存实现，App 重启后不会恢复（iOS 会持久化）。
- 全局错误页（500）机制：Flutter 侧目前通过 `NetworkEvents.emitServerError` 发送事件，但 UI 是否已有统一的全局展示层需要确认/补齐。
- 路由架构：当前使用 `Navigator` 直推页面；若后续复杂化可考虑集中路由/状态管理（但不要在没需求时引入重量级框架）。

## 8. 常见坑/约束（给后续 Agent）

- Flutter 的 `Uri.resolve`：baseUrl 必须保证 trailing slash，否则会丢掉 base path（已在 `ApiClient._buildUrl` 处理）。
- 资源分辨率目录：Flutter 用 `2.0x/3.0x` 目录识别 variant。
- 对齐 iOS 时尽量“用源码数值说话”：alpha、cornerRadius、shadow、stops 这些不要凭感觉。

---

如需扩展本文件：建议每次新增模块/关键行为后，都补一段“模块边界 + 关键文件 + 已对齐 iOS 的参数/坑”。
