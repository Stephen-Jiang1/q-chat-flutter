// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'q-chat';

  @override
  String get homeTitle => '热门股票';

  @override
  String get homeRegionHk => '香港';

  @override
  String get homeRegionUs => '美国';

  @override
  String get homeDataTitle => '你更偏好哪些数据？';

  @override
  String get homeInputPlaceholder => '输入你的问题…';

  @override
  String get homeDisclaimer => 'AI 生成内容仅供参考，不构成投资建议。';

  @override
  String homeDailyAttempts(String value) {
    return '今日剩余次数：$value';
  }

  @override
  String get homeTagRsi => 'RSI';

  @override
  String get homeTagMacd => 'MACD';

  @override
  String get homeTagPrice => '价格';

  @override
  String get homeTagVolume => '成交量';

  @override
  String get homeTagTimer => '计时器';

  @override
  String get homeTagTimeOfDay => '日内时段';

  @override
  String get homeTagEarnings => '财报';

  @override
  String get homeTagBollingerBands => '布林带';

  @override
  String get homeTagActivePattern => '活跃模式';

  @override
  String get strategyCardFooter => '每分钟评估一次';

  @override
  String get strategyActionQuickTest => '快速测试';

  @override
  String get strategyActionLiveTrade => '实盘交易';

  @override
  String get strategyActionPaperTrade => '模拟交易';

  @override
  String get strategyActionEdit => '编辑';

  @override
  String get conditionBadgeBuy => '买入';

  @override
  String get conditionBadgeSell => '卖出';

  @override
  String strategySharesOnlyFormat(int count) {
    return '$count 股';
  }

  @override
  String chartRecentPriceTitle(String stock) {
    return '$stock 的近期价格数据';
  }

  @override
  String technicalIndicatorTitle(String stock) {
    return '$stock 技术指标';
  }

  @override
  String supportResistanceTitle(String stock) {
    return '$stock的支撑/压力位';
  }

  @override
  String get supportResistanceDefinitionLabel => '定义';

  @override
  String get supportResistanceDefinitionSupport =>
      '支撑位是指股价下跌过程中可能遇到的支撑，从而出现价格止跌回稳的价位。';

  @override
  String get supportResistanceDefinitionResistance =>
      '压力位是指股价上涨过程中可能遇到压力，从而出现价格反转下跌的价位。';

  @override
  String supportResistanceResistanceLevel(int level) {
    return '压力位 $level';
  }

  @override
  String supportResistanceSupportLevel(int level) {
    return '支撑位 $level';
  }

  @override
  String get authLoginOrSignUp => '登录或注册';

  @override
  String get authLogin => '登录';

  @override
  String get authEmailLabel => '我的邮箱';

  @override
  String get authEmailHint => '请输入邮箱地址';

  @override
  String get authPasswordLabel => '我的密码';

  @override
  String get authPasswordHint => '请输入密码';

  @override
  String get authBackToSignUp => '返回注册';

  @override
  String get authForgotPassword => '忘记密码？';

  @override
  String get authInvalidEmail => '请输入有效邮箱';

  @override
  String get authPasswordEmpty => '请输入密码';

  @override
  String get authServerError => '服务器错误';

  @override
  String get authTooManyRequests => '操作过于频繁，请稍后再试';

  @override
  String get authSendCodeFailed => '发送验证码失败';

  @override
  String get authLoginSuccess => '登录成功';

  @override
  String get authLoggedInStatus => '已登录';

  @override
  String get authNotLoggedInStatus => '未登录';

  @override
  String authOpenLinkStub(String url) {
    return '打开链接：$url（暂未接入）';
  }

  @override
  String get authAgreementNeedConfirm => '请先阅读并同意用户协议与隐私政策';

  @override
  String get commonCancel => '取消';

  @override
  String get commonAgree => '同意';

  @override
  String get commonOk => '确定';

  @override
  String get commonSubmit => '提交';

  @override
  String get commonSuccess => '成功';

  @override
  String get errorEmptyCode => '请输入验证码';

  @override
  String get errorEmptyPassword => '请输入密码';

  @override
  String get authCardTitle => '登录或注册账号';

  @override
  String get authCardSubtitle => '解锁专业交易';

  @override
  String get authOr => '或';

  @override
  String get authWeChat => '微信';

  @override
  String get authGoogle => 'Google';

  @override
  String get authFacebook => 'Facebook';

  @override
  String get authApple => 'Apple';

  @override
  String get authAgreementPrefix => '我已阅读并同意';

  @override
  String get authAgreementAnd => '和';

  @override
  String get authUserAgreement => '《用户协议》';

  @override
  String get authPrivacyPolicy => '《隐私政策》';

  @override
  String get verifyEmailTitle => '验证邮箱';

  @override
  String verifyEmailSubtitle(String email) {
    return '6 位验证码已发送至\n$email。请在 30 分钟内输入。';
  }

  @override
  String get verifyEmailCodeLabel => '验证码';

  @override
  String get verifyEmailNext => '下一步';

  @override
  String get verifyEmailNeed6Digits => '请输入 6 位验证码';

  @override
  String get verifyEmailDidNotReceive => '没有收到验证码？';

  @override
  String get verifyEmailDidNotReceiveHint => '如果长时间未收到验证码，请稍后重试或检查垃圾邮件。';

  @override
  String get verifyEmailVerifySuccessStub => '验证码验证成功';

  @override
  String verifyEmailCodeSentSeconds(int seconds) {
    return '已发送 ${seconds}s';
  }

  @override
  String get verifyEmailGetCode => '获取验证码';

  @override
  String get forgotPasswordMailboxTitle => '忘记密码';

  @override
  String get forgotPasswordMailboxDesc =>
      '如果系统找到有效的邮箱地址，我们会向您发送重置密码邮件。\n请点击邮件中的链接重置密码。';

  @override
  String get forgotPasswordBackToLogin => '返回登录';

  @override
  String get resetPasswordTitle => '输入验证码与新密码';

  @override
  String get resetPasswordCodePlaceholder => '验证码';

  @override
  String get resetPasswordNewPasswordPlaceholder => '新密码';

  @override
  String get resetPasswordSuccess => '密码重置成功。';

  @override
  String get registerPasswordTitle => '创建密码';

  @override
  String get registerPasswordLabel => '密码';

  @override
  String get registerPasswordHint => '请输入密码';

  @override
  String get registerPasswordRuleLength => '8-128 位';

  @override
  String get registerPasswordRuleNumber => '包含数字';

  @override
  String get registerPasswordRuleUpper => '包含大写字母';

  @override
  String get registerPasswordNext => '下一步';

  @override
  String get registerPasswordInvalid => '请输入有效密码';

  @override
  String get registerNameTitle => '填写姓名';

  @override
  String get registerNameFirst => '名';

  @override
  String get registerNameLast => '姓';

  @override
  String get registerNameNext => '下一步';

  @override
  String get registerErrorFailed => '注册失败，请稍后重试';

  @override
  String get registerSuccessTitle => '注册成功';

  @override
  String get registerSuccessDesc => '账号创建成功';

  @override
  String get registerSuccessCta => '开始使用';

  @override
  String get strategyAgentTitle => '策略助手';

  @override
  String get strategyEditFieldStrategyName => '策略名称';

  @override
  String get strategyEditSectionAssets => '资产';

  @override
  String get strategyEditFieldStock => '股票';

  @override
  String get strategyEditPlaceholderSearchAssets => '输入股票代码或名称搜索...';

  @override
  String get strategyEditFieldQuantity => '数量';

  @override
  String get strategyEditPlaceholderEnterQuantity => '输入数量';

  @override
  String get strategyEditFieldShares => '股数';

  @override
  String get strategyConditionPlaceholder => '请输入条件';

  @override
  String get strategyActionAdd => '+ 添加动作';

  @override
  String get strategyActionBuy => '买入';

  @override
  String get strategyActionSell => '卖出';

  @override
  String get strategyActionTakeProfit => '止盈';

  @override
  String get strategyActionStopLoss => '止损';

  @override
  String get strategyEditErrorSaveFailed => '保存条件失败，请重试。';

  @override
  String strategyEditAssetSharesFormat(int quantity, String symbol) {
    return '$quantity 股 $symbol';
  }

  @override
  String get commonSave => '保存';

  @override
  String get commonNext => '下一步';

  @override
  String get strategyDefaultName => '策略';

  @override
  String get strategyExecutionTitle => '运行策略';

  @override
  String get strategyExecutionSectionPortfolio => '组合';

  @override
  String get strategyExecutionSectionEstimatedMinCash => '预计最低资金';

  @override
  String get strategyExecutionDescBasedOnMarketPrices => '基于当前市场价格';

  @override
  String get strategyExecutionSectionInitialCash => '初始资金';

  @override
  String get strategyExecutionPlaceholderEnterAmount => '输入金额';

  @override
  String get strategyExecutionAccessibilitySwitchCurrency => '切换币种';

  @override
  String get strategyExecutionButtonRun => '运行策略';

  @override
  String strategyExecutionWarningInsufficientForEstimatedRequired(
    String amount,
    String currency,
  ) {
    return '⚠️ 初始资金低于预计所需资金 $amount $currency。策略可能无法正常执行。';
  }

  @override
  String get strategyExecutionWarningUnableToEstimate => '⚠️ 无法估算所需资金，请确保资金充足。';

  @override
  String strategyExecutionWarningInsufficientFundsAvailable(
    String amount,
    String currency,
  ) {
    return '⚠️ 资金不足。请降低目标资金或增加资金。可用：$amount $currency';
  }

  @override
  String get strategyExecutionLoadingCreatingStrategy => '正在创建策略...';

  @override
  String get strategyExecutionSuccessCreated => '策略创建成功。';

  @override
  String strategyExecutionErrorCreateFailed(String error) {
    return '创建策略失败：$error';
  }

  @override
  String get portfolioSelectTitle => '选择组合';

  @override
  String get portfolioBuyingPower => '购买力：';

  @override
  String portfolioBuyingPowerAmount(String amount, String currency) {
    return '购买力：$amount $currency';
  }

  @override
  String get tabAIAssistant => 'AI助手';

  @override
  String get tabPortfolio => '持仓';

  @override
  String get tabOrders => '跟单';

  @override
  String get tabProfile => '我的';

  @override
  String get authRememberPassword => '记住密码';

  @override
  String get authAutoLogin => '自动登录';

  @override
  String get mySubscriptionPlan => '订阅计划';

  @override
  String get myLanguage => '语言';

  @override
  String get myTheme => '主题';

  @override
  String get myThemeAutomatic => '自动';

  @override
  String get myThemeLight => '浅色';

  @override
  String get myThemeDark => '深色';

  @override
  String get myAccount => '账户';

  @override
  String get myManagePassword => '管理密码';

  @override
  String get myReferral => '推荐码';

  @override
  String get myContactUs => '联系我们';

  @override
  String get myHelpCenter => '帮助中心';

  @override
  String get myLogout => '退出登录';

  @override
  String get myLogoutConfirm => '确定要退出登录吗？';

  @override
  String get commonConfirm => '确认';

  @override
  String get commonComingSoon => '即将推出';

  @override
  String get contactName => '姓名';

  @override
  String get contactNamePlaceholder => '请输入姓名';

  @override
  String get contactEmail => '邮箱';

  @override
  String get contactEmailPlaceholder => '请输入邮箱';

  @override
  String get contactMessage => '留言';

  @override
  String get contactMessagePlaceholder => '请输入留言（至少5个字符）';

  @override
  String get contactSubmitSuccess => '消息发送成功！';

  @override
  String get contactSubmitError => '发送失败，请重试。';

  @override
  String get passwordChangeTitle => '修改密码';

  @override
  String get passwordCurrent => '当前密码';

  @override
  String get passwordNew => '新密码';

  @override
  String get passwordConfirm => '确认密码';

  @override
  String get passwordPlaceholderCurrent => '请输入当前密码';

  @override
  String get passwordPlaceholderNew => '请输入新密码';

  @override
  String get passwordPlaceholderConfirm => '请确认新密码';

  @override
  String get passwordForgot => '忘记密码？';

  @override
  String get passwordMismatch => '两次输入的密码不一致';

  @override
  String get passwordRuleLength => '8-128位字符';

  @override
  String get passwordRuleNumber => '至少1个数字';

  @override
  String get passwordRuleUpper => '至少1个大写字母';

  @override
  String get passwordUpdatedSuccess => '密码修改成功';

  @override
  String get accountProfilePicture => '头像';

  @override
  String get accountName => '姓名';

  @override
  String get accountGender => '性别';

  @override
  String get accountPhone => '手机号';

  @override
  String get accountEmail => '邮箱';

  @override
  String get referralLinkTitle => '你的推荐链接';

  @override
  String get referralShare => '分享';

  @override
  String get referralGenerate => '生成推荐码';

  @override
  String get referralCopied => '推荐链接已复制到剪贴板';

  @override
  String get referralHintLink => '分享推荐链接给朋友，好友注册成功后可获得奖励。';

  @override
  String get referralVerifyTitle => '员工验证';

  @override
  String get referralPlaceholderCorporateEmail => '企业邮箱地址';

  @override
  String get referralVerify => '验证';

  @override
  String get referralHintVerify => '验证企业邮箱以解锁员工福利。';

  @override
  String get subscriptionHeaderTitle => '升级您的体验';

  @override
  String get subscriptionFeaturesHeader => '计划功能';

  @override
  String get subscriptionCtaSubscribeNow => '立即订阅';

  @override
  String get subscriptionCtaChangeSubscription => '更改订阅';

  @override
  String get subscriptionCancelButton => '取消订阅';

  @override
  String get subscriptionCancelConfirmTitle => '取消订阅';

  @override
  String get subscriptionCancelConfirmMessage =>
      '确定要取消订阅吗？您将在当前计费周期结束后失去高级功能的访问权限。';

  @override
  String get subscriptionCancelConfirmCancel => '保留订阅';

  @override
  String get subscriptionCancelConfirmOk => '取消订阅';

  @override
  String get billingMonthly => '按月计费';

  @override
  String get billingAnnually => '按年计费';

  @override
  String get trialBannerPrefix => '7天免费试用';

  @override
  String get trialBannerSuffix => '计划';

  @override
  String get featureDailyTests => '每日快速测试';

  @override
  String get featurePaperPortfolios => '模拟交易组合';

  @override
  String get featureAutomation => '策略自动化总数';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appTitle => 'q-chat';

  @override
  String get homeTitle => '热门股票';

  @override
  String get homeRegionHk => '香港';

  @override
  String get homeRegionUs => '美国';

  @override
  String get homeDataTitle => '你更偏好哪些数据？';

  @override
  String get homeInputPlaceholder => '输入你的问题…';

  @override
  String get homeDisclaimer => 'AI 生成内容仅供参考，不构成投资建议。';

  @override
  String homeDailyAttempts(String value) {
    return '今日剩余次数：$value';
  }

  @override
  String get homeTagRsi => 'RSI';

  @override
  String get homeTagMacd => 'MACD';

  @override
  String get homeTagPrice => '价格';

  @override
  String get homeTagVolume => '成交量';

  @override
  String get homeTagTimer => '计时器';

  @override
  String get homeTagTimeOfDay => '日内时段';

  @override
  String get homeTagEarnings => '财报';

  @override
  String get homeTagBollingerBands => '布林带';

  @override
  String get homeTagActivePattern => '活跃模式';

  @override
  String get strategyCardFooter => '每分钟评估一次';

  @override
  String get strategyActionQuickTest => '快速测试';

  @override
  String get strategyActionLiveTrade => '实盘交易';

  @override
  String get strategyActionPaperTrade => '模拟交易';

  @override
  String get strategyActionEdit => '编辑';

  @override
  String get conditionBadgeBuy => '买入';

  @override
  String get conditionBadgeSell => '卖出';

  @override
  String strategySharesOnlyFormat(int count) {
    return '$count 股';
  }

  @override
  String chartRecentPriceTitle(String stock) {
    return '$stock 的近期价格数据';
  }

  @override
  String technicalIndicatorTitle(String stock) {
    return '$stock 技术指标';
  }

  @override
  String supportResistanceTitle(String stock) {
    return '$stock的支撑/压力位';
  }

  @override
  String get supportResistanceDefinitionLabel => '定义';

  @override
  String get supportResistanceDefinitionSupport =>
      '支撑位是指股价下跌过程中可能遇到的支撑，从而出现价格止跌回稳的价位。';

  @override
  String get supportResistanceDefinitionResistance =>
      '压力位是指股价上涨过程中可能遇到压力，从而出现价格反转下跌的价位。';

  @override
  String supportResistanceResistanceLevel(int level) {
    return '压力位 $level';
  }

  @override
  String supportResistanceSupportLevel(int level) {
    return '支撑位 $level';
  }

  @override
  String get authLoginOrSignUp => '登录或注册';

  @override
  String get authLogin => '登录';

  @override
  String get authEmailLabel => '我的邮箱';

  @override
  String get authEmailHint => '请输入邮箱地址';

  @override
  String get authPasswordLabel => '我的密码';

  @override
  String get authPasswordHint => '请输入密码';

  @override
  String get authBackToSignUp => '返回注册';

  @override
  String get authForgotPassword => '忘记密码？';

  @override
  String get authInvalidEmail => '请输入有效邮箱';

  @override
  String get authPasswordEmpty => '请输入密码';

  @override
  String get authServerError => '服务器错误';

  @override
  String get authTooManyRequests => '操作过于频繁，请稍后再试';

  @override
  String get authSendCodeFailed => '发送验证码失败';

  @override
  String get authLoginSuccess => '登录成功';

  @override
  String get authLoggedInStatus => '已登录';

  @override
  String get authNotLoggedInStatus => '未登录';

  @override
  String authOpenLinkStub(String url) {
    return '打开链接：$url（暂未接入）';
  }

  @override
  String get authAgreementNeedConfirm => '请先阅读并同意用户协议与隐私政策';

  @override
  String get commonCancel => '取消';

  @override
  String get commonAgree => '同意';

  @override
  String get commonOk => '确定';

  @override
  String get commonSubmit => '提交';

  @override
  String get commonSuccess => '成功';

  @override
  String get errorEmptyCode => '请输入验证码';

  @override
  String get errorEmptyPassword => '请输入密码';

  @override
  String get authCardTitle => '登录或注册账号';

  @override
  String get authCardSubtitle => '解锁专业交易';

  @override
  String get authOr => '或';

  @override
  String get authWeChat => '微信';

  @override
  String get authGoogle => 'Google';

  @override
  String get authFacebook => 'Facebook';

  @override
  String get authApple => 'Apple';

  @override
  String get authAgreementPrefix => '我已阅读并同意';

  @override
  String get authAgreementAnd => '和';

  @override
  String get authUserAgreement => '《用户协议》';

  @override
  String get authPrivacyPolicy => '《隐私政策》';

  @override
  String get verifyEmailTitle => '验证邮箱';

  @override
  String verifyEmailSubtitle(String email) {
    return '6 位验证码已发送至\n$email。请在 30 分钟内输入。';
  }

  @override
  String get verifyEmailCodeLabel => '验证码';

  @override
  String get verifyEmailNext => '下一步';

  @override
  String get verifyEmailNeed6Digits => '请输入 6 位验证码';

  @override
  String get verifyEmailDidNotReceive => '没有收到验证码？';

  @override
  String get verifyEmailDidNotReceiveHint => '如果长时间未收到验证码，请稍后重试或检查垃圾邮件。';

  @override
  String get verifyEmailVerifySuccessStub => '验证码验证成功';

  @override
  String verifyEmailCodeSentSeconds(int seconds) {
    return '已发送 ${seconds}s';
  }

  @override
  String get verifyEmailGetCode => '获取验证码';

  @override
  String get forgotPasswordMailboxTitle => '忘记密码';

  @override
  String get forgotPasswordMailboxDesc =>
      '如果系统找到有效的邮箱地址，我们会向您发送重置密码邮件。\n请点击邮件中的链接重置密码。';

  @override
  String get forgotPasswordBackToLogin => '返回登录';

  @override
  String get resetPasswordTitle => '输入验证码与新密码';

  @override
  String get resetPasswordCodePlaceholder => '验证码';

  @override
  String get resetPasswordNewPasswordPlaceholder => '新密码';

  @override
  String get resetPasswordSuccess => '密码重置成功。';

  @override
  String get registerPasswordTitle => '创建密码';

  @override
  String get registerPasswordLabel => '密码';

  @override
  String get registerPasswordHint => '请输入密码';

  @override
  String get registerPasswordRuleLength => '8-128 位';

  @override
  String get registerPasswordRuleNumber => '包含数字';

  @override
  String get registerPasswordRuleUpper => '包含大写字母';

  @override
  String get registerPasswordNext => '下一步';

  @override
  String get registerPasswordInvalid => '请输入有效密码';

  @override
  String get registerNameTitle => '填写姓名';

  @override
  String get registerNameFirst => '名';

  @override
  String get registerNameLast => '姓';

  @override
  String get registerNameNext => '下一步';

  @override
  String get registerErrorFailed => '注册失败，请稍后重试';

  @override
  String get registerSuccessTitle => '注册成功';

  @override
  String get registerSuccessDesc => '账号创建成功';

  @override
  String get registerSuccessCta => '开始使用';

  @override
  String get mySubscriptionPlan => '订阅计划';

  @override
  String get myLanguage => '语言';

  @override
  String get myTheme => '主题';

  @override
  String get myThemeAutomatic => '自动';

  @override
  String get myThemeLight => '浅色';

  @override
  String get myThemeDark => '深色';

  @override
  String get myAccount => '账户';

  @override
  String get myManagePassword => '管理密码';

  @override
  String get myReferral => '推荐码';

  @override
  String get myContactUs => '联系我们';

  @override
  String get myHelpCenter => '帮助中心';

  @override
  String get myLogout => '退出登录';

  @override
  String get myLogoutConfirm => '确定要退出登录吗？';

  @override
  String get commonConfirm => '确认';

  @override
  String get commonComingSoon => '即将推出';

  @override
  String get contactName => '姓名';

  @override
  String get contactNamePlaceholder => '请输入姓名';

  @override
  String get contactEmail => '邮箱';

  @override
  String get contactEmailPlaceholder => '请输入邮箱';

  @override
  String get contactMessage => '留言';

  @override
  String get contactMessagePlaceholder => '请输入留言（至少5个字符）';

  @override
  String get contactSubmitSuccess => '消息发送成功！';

  @override
  String get contactSubmitError => '发送失败，请重试。';

  @override
  String get passwordChangeTitle => '修改密码';

  @override
  String get passwordCurrent => '当前密码';

  @override
  String get passwordNew => '新密码';

  @override
  String get passwordConfirm => '确认密码';

  @override
  String get passwordPlaceholderCurrent => '请输入当前密码';

  @override
  String get passwordPlaceholderNew => '请输入新密码';

  @override
  String get passwordPlaceholderConfirm => '请确认新密码';

  @override
  String get passwordForgot => '忘记密码？';

  @override
  String get passwordMismatch => '两次输入的密码不一致';

  @override
  String get passwordRuleLength => '8-128位字符';

  @override
  String get passwordRuleNumber => '至少1个数字';

  @override
  String get passwordRuleUpper => '至少1个大写字母';

  @override
  String get passwordUpdatedSuccess => '密码修改成功';

  @override
  String get accountProfilePicture => '头像';

  @override
  String get accountName => '姓名';

  @override
  String get accountGender => '性别';

  @override
  String get accountPhone => '手机号';

  @override
  String get accountEmail => '邮箱';

  @override
  String get referralLinkTitle => '你的推荐链接';

  @override
  String get referralShare => '分享';

  @override
  String get referralGenerate => '生成推荐码';

  @override
  String get referralCopied => '推荐链接已复制到剪贴板';

  @override
  String get referralHintLink => '分享推荐链接给朋友，好友注册成功后可获得奖励。';

  @override
  String get referralVerifyTitle => '员工验证';

  @override
  String get referralPlaceholderCorporateEmail => '企业邮箱地址';

  @override
  String get referralVerify => '验证';

  @override
  String get referralHintVerify => '验证企业邮箱以解锁员工福利。';

  @override
  String get subscriptionHeaderTitle => '升级您的体验';

  @override
  String get subscriptionFeaturesHeader => '计划功能';

  @override
  String get subscriptionCtaSubscribeNow => '立即订阅';

  @override
  String get subscriptionCtaChangeSubscription => '更改订阅';

  @override
  String get subscriptionCancelButton => '取消订阅';

  @override
  String get subscriptionCancelConfirmTitle => '取消订阅';

  @override
  String get subscriptionCancelConfirmMessage =>
      '确定要取消订阅吗？您将在当前计费周期结束后失去高级功能的访问权限。';

  @override
  String get subscriptionCancelConfirmCancel => '保留订阅';

  @override
  String get subscriptionCancelConfirmOk => '取消订阅';

  @override
  String get billingMonthly => '按月计费';

  @override
  String get billingAnnually => '按年计费';

  @override
  String get trialBannerPrefix => '7天免费试用';

  @override
  String get trialBannerSuffix => '计划';

  @override
  String get featureDailyTests => '每日快速测试';

  @override
  String get featurePaperPortfolios => '模拟交易组合';

  @override
  String get featureAutomation => '策略自动化总数';
}

/// The translations for Chinese, as used in Hong Kong, using the Han script (`zh_Hant_HK`).
class AppLocalizationsZhHantHk extends AppLocalizationsZh {
  AppLocalizationsZhHantHk() : super('zh_Hant_HK');

  @override
  String get appTitle => 'q-chat';

  @override
  String get homeTitle => '熱門股票';

  @override
  String get homeRegionHk => '香港';

  @override
  String get homeRegionUs => '美國';

  @override
  String get homeDataTitle => '你更偏好哪些數據？';

  @override
  String get homeInputPlaceholder => '輸入你的問題…';

  @override
  String get homeDisclaimer => 'AI 生成內容僅供參考，不構成投資建議。';

  @override
  String homeDailyAttempts(String value) {
    return '今日剩餘次數：$value';
  }

  @override
  String get homeTagRsi => 'RSI';

  @override
  String get homeTagMacd => 'MACD';

  @override
  String get homeTagPrice => '價格';

  @override
  String get homeTagVolume => '成交量';

  @override
  String get homeTagTimer => '計時器';

  @override
  String get homeTagTimeOfDay => '日內時段';

  @override
  String get homeTagEarnings => '財報';

  @override
  String get homeTagBollingerBands => '布林帶';

  @override
  String get homeTagActivePattern => '活躍模式';

  @override
  String get strategyCardFooter => '每分鐘評估一次';

  @override
  String get strategyActionQuickTest => '快速測試';

  @override
  String get strategyActionLiveTrade => '實盤交易';

  @override
  String get strategyActionPaperTrade => '模擬交易';

  @override
  String get strategyActionEdit => '編輯';

  @override
  String get conditionBadgeBuy => '買入';

  @override
  String get conditionBadgeSell => '賣出';

  @override
  String strategySharesOnlyFormat(int count) {
    return '$count 股';
  }

  @override
  String chartRecentPriceTitle(String stock) {
    return '$stock 的近期價格數據';
  }

  @override
  String technicalIndicatorTitle(String stock) {
    return '$stock 技術指標';
  }

  @override
  String supportResistanceTitle(String stock) {
    return '$stock的支撐/壓力位';
  }

  @override
  String get supportResistanceDefinitionLabel => '定義';

  @override
  String get supportResistanceDefinitionSupport =>
      '支撐位是指股價下跌過程中可能遇到的支撐，從而出現價格止跌回穩的價位。';

  @override
  String get supportResistanceDefinitionResistance =>
      '壓力位是指股價上漲過程中可能遇到壓力，從而出現價格反轉下跌的價位。';

  @override
  String supportResistanceResistanceLevel(int level) {
    return '壓力位 $level';
  }

  @override
  String supportResistanceSupportLevel(int level) {
    return '支撐位 $level';
  }

  @override
  String get authLoginOrSignUp => '登入或註冊';

  @override
  String get authLogin => '登入';

  @override
  String get authEmailLabel => '我的電郵';

  @override
  String get authEmailHint => '請輸入電郵地址';

  @override
  String get authPasswordLabel => '我的密碼';

  @override
  String get authPasswordHint => '請輸入密碼';

  @override
  String get authBackToSignUp => '返回註冊';

  @override
  String get authForgotPassword => '忘記密碼？';

  @override
  String get authInvalidEmail => '請輸入有效電郵';

  @override
  String get authPasswordEmpty => '請輸入密碼';

  @override
  String get authServerError => '伺服器錯誤';

  @override
  String get authTooManyRequests => '操作過於頻繁，請稍後再試';

  @override
  String get authSendCodeFailed => '發送驗證碼失敗';

  @override
  String get authLoginSuccess => '登入成功';

  @override
  String get authLoggedInStatus => '已登入';

  @override
  String get authNotLoggedInStatus => '未登入';

  @override
  String authOpenLinkStub(String url) {
    return '打開連結：$url（暫未接入）';
  }

  @override
  String get authAgreementNeedConfirm => '請先閱讀並同意用戶協議與私隱政策';

  @override
  String get commonCancel => '取消';

  @override
  String get commonAgree => '同意';

  @override
  String get commonOk => '確定';

  @override
  String get commonSubmit => '提交';

  @override
  String get commonSuccess => '成功';

  @override
  String get errorEmptyCode => '請輸入驗證碼';

  @override
  String get errorEmptyPassword => '請輸入密碼';

  @override
  String get authCardTitle => '登入或註冊帳號';

  @override
  String get authCardSubtitle => '解鎖專業交易';

  @override
  String get authOr => '或';

  @override
  String get authWeChat => '微信';

  @override
  String get authGoogle => 'Google';

  @override
  String get authFacebook => 'Facebook';

  @override
  String get authApple => 'Apple';

  @override
  String get authAgreementPrefix => '我已閱讀並同意';

  @override
  String get authAgreementAnd => '和';

  @override
  String get authUserAgreement => '《用戶協議》';

  @override
  String get authPrivacyPolicy => '《私隱政策》';

  @override
  String get verifyEmailTitle => '驗證電郵';

  @override
  String verifyEmailSubtitle(String email) {
    return '6 位驗證碼已發送至\n$email。請於 30 分鐘內輸入。';
  }

  @override
  String get verifyEmailCodeLabel => '驗證碼';

  @override
  String get verifyEmailNext => '下一步';

  @override
  String get verifyEmailNeed6Digits => '請輸入 6 位驗證碼';

  @override
  String get verifyEmailDidNotReceive => '未收到驗證碼？';

  @override
  String get verifyEmailDidNotReceiveHint => '如長時間未收到驗證碼，請稍後再試或檢查垃圾郵件。';

  @override
  String get verifyEmailVerifySuccessStub => '驗證碼驗證成功';

  @override
  String verifyEmailCodeSentSeconds(int seconds) {
    return '已發送 ${seconds}s';
  }

  @override
  String get verifyEmailGetCode => '獲取驗證碼';

  @override
  String get forgotPasswordMailboxTitle => '忘記密碼';

  @override
  String get forgotPasswordMailboxDesc =>
      '如系統找到有效的電郵地址，我們會向您發送重置密碼電郵。\n請點擊電郵中的連結重置密碼。';

  @override
  String get forgotPasswordBackToLogin => '返回登入';

  @override
  String get resetPasswordTitle => '輸入驗證碼及新密碼';

  @override
  String get resetPasswordCodePlaceholder => '驗證碼';

  @override
  String get resetPasswordNewPasswordPlaceholder => '新密碼';

  @override
  String get resetPasswordSuccess => '密碼重置成功。';

  @override
  String get registerPasswordTitle => '建立密碼';

  @override
  String get registerPasswordLabel => '密碼';

  @override
  String get registerPasswordHint => '請輸入密碼';

  @override
  String get registerPasswordRuleLength => '8-128 位';

  @override
  String get registerPasswordRuleNumber => '包含數字';

  @override
  String get registerPasswordRuleUpper => '包含大寫字母';

  @override
  String get registerPasswordNext => '下一步';

  @override
  String get registerPasswordInvalid => '請輸入有效密碼';

  @override
  String get registerNameTitle => '填寫姓名';

  @override
  String get registerNameFirst => '名';

  @override
  String get registerNameLast => '姓';

  @override
  String get registerNameNext => '下一步';

  @override
  String get registerErrorFailed => '註冊失敗，請稍後再試';

  @override
  String get registerSuccessTitle => '註冊成功';

  @override
  String get registerSuccessDesc => '帳號建立成功';

  @override
  String get registerSuccessCta => '開始使用';

  @override
  String get strategyAgentTitle => '策略助手';

  @override
  String get strategyEditFieldStrategyName => '策略名稱';

  @override
  String get strategyEditSectionAssets => '資產';

  @override
  String get strategyEditFieldStock => '股票';

  @override
  String get strategyEditPlaceholderSearchAssets => '輸入股票代碼或名稱搜尋...';

  @override
  String get strategyEditFieldQuantity => '數量';

  @override
  String get strategyEditPlaceholderEnterQuantity => '輸入數量';

  @override
  String get strategyEditFieldShares => '股數';

  @override
  String get strategyConditionPlaceholder => '請輸入條件';

  @override
  String get strategyActionAdd => '+ 添加動作';

  @override
  String get strategyActionBuy => '買入';

  @override
  String get strategyActionSell => '賣出';

  @override
  String get strategyActionTakeProfit => '止盈';

  @override
  String get strategyActionStopLoss => '止損';

  @override
  String get strategyEditErrorSaveFailed => '保存條件失敗，請重試。';

  @override
  String strategyEditAssetSharesFormat(int quantity, String symbol) {
    return '$quantity 股 $symbol';
  }

  @override
  String get commonSave => '保存';

  @override
  String get commonNext => '下一步';

  @override
  String get strategyDefaultName => '策略';

  @override
  String get strategyExecutionTitle => '運行策略';

  @override
  String get strategyExecutionSectionPortfolio => '組合';

  @override
  String get strategyExecutionSectionEstimatedMinCash => '預計最低資金';

  @override
  String get strategyExecutionDescBasedOnMarketPrices => '基於當前市場價格';

  @override
  String get strategyExecutionSectionInitialCash => '初始資金';

  @override
  String get strategyExecutionPlaceholderEnterAmount => '輸入金額';

  @override
  String get strategyExecutionAccessibilitySwitchCurrency => '切換幣種';

  @override
  String get strategyExecutionButtonRun => '運行策略';

  @override
  String strategyExecutionWarningInsufficientForEstimatedRequired(
    String amount,
    String currency,
  ) {
    return '⚠️ 初始資金低於預計所需資金 $amount $currency。策略可能無法正常執行。';
  }

  @override
  String get strategyExecutionWarningUnableToEstimate => '⚠️ 無法估算所需資金，請確保資金充足。';

  @override
  String strategyExecutionWarningInsufficientFundsAvailable(
    String amount,
    String currency,
  ) {
    return '⚠️ 資金不足。請降低目標資金或增加資金。可用：$amount $currency';
  }

  @override
  String get strategyExecutionLoadingCreatingStrategy => '正在創建策略...';

  @override
  String get strategyExecutionSuccessCreated => '策略創建成功。';

  @override
  String strategyExecutionErrorCreateFailed(String error) {
    return '創建策略失敗：$error';
  }

  @override
  String get portfolioSelectTitle => '選擇組合';

  @override
  String get portfolioBuyingPower => '購買力：';

  @override
  String portfolioBuyingPowerAmount(String amount, String currency) {
    return '購買力：$amount $currency';
  }

  @override
  String get tabAIAssistant => 'AI助手';

  @override
  String get tabPortfolio => '持倉';

  @override
  String get tabOrders => '跟單';

  @override
  String get tabProfile => '我的';

  @override
  String get authRememberPassword => '記住密碼';

  @override
  String get authAutoLogin => '自動登錄';

  @override
  String get mySubscriptionPlan => '訂閱計劃';

  @override
  String get myLanguage => '語言';

  @override
  String get myTheme => '主題';

  @override
  String get myThemeAutomatic => '自動';

  @override
  String get myThemeLight => '淺色';

  @override
  String get myThemeDark => '深色';

  @override
  String get myAccount => '帳戶';

  @override
  String get myManagePassword => '管理密碼';

  @override
  String get myReferral => '推薦碼';

  @override
  String get myContactUs => '聯繫我們';

  @override
  String get myHelpCenter => '幫助中心';

  @override
  String get myLogout => '登出';

  @override
  String get myLogoutConfirm => '確定要登出嗎？';

  @override
  String get commonConfirm => '確認';

  @override
  String get commonComingSoon => '即將推出';

  @override
  String get contactName => '姓名';

  @override
  String get contactNamePlaceholder => '請輸入姓名';

  @override
  String get contactEmail => '電郵';

  @override
  String get contactEmailPlaceholder => '請輸入電郵';

  @override
  String get contactMessage => '留言';

  @override
  String get contactMessagePlaceholder => '請輸入留言（至少5個字符）';

  @override
  String get contactSubmitSuccess => '訊息發送成功！';

  @override
  String get contactSubmitError => '發送失敗，請重試。';

  @override
  String get passwordChangeTitle => '更改密碼';

  @override
  String get passwordCurrent => '目前密碼';

  @override
  String get passwordNew => '新密碼';

  @override
  String get passwordConfirm => '確認密碼';

  @override
  String get passwordPlaceholderCurrent => '請輸入目前密碼';

  @override
  String get passwordPlaceholderNew => '請輸入新密碼';

  @override
  String get passwordPlaceholderConfirm => '請確認新密碼';

  @override
  String get passwordForgot => '忘記密碼？';

  @override
  String get passwordMismatch => '兩次輸入的密碼不一致';

  @override
  String get passwordRuleLength => '8-128位字符';

  @override
  String get passwordRuleNumber => '至少1個數字';

  @override
  String get passwordRuleUpper => '至少1個大寫字母';

  @override
  String get passwordUpdatedSuccess => '密碼更改成功';

  @override
  String get accountProfilePicture => '頭像';

  @override
  String get accountName => '姓名';

  @override
  String get accountGender => '性別';

  @override
  String get accountPhone => '電話號碼';

  @override
  String get accountEmail => '電郵';

  @override
  String get referralLinkTitle => '你的推薦連結';

  @override
  String get referralShare => '分享';

  @override
  String get referralGenerate => '生成推薦碼';

  @override
  String get referralCopied => '推薦連結已複製到剪貼簿';

  @override
  String get referralHintLink => '分享推薦連結給朋友，好友註冊成功後可獲得獎勵。';

  @override
  String get referralVerifyTitle => '員工驗證';

  @override
  String get referralPlaceholderCorporateEmail => '企業電郵地址';

  @override
  String get referralVerify => '驗證';

  @override
  String get referralHintVerify => '驗證企業電郵以解鎖員工福利。';

  @override
  String get subscriptionHeaderTitle => '升級您的體驗';

  @override
  String get subscriptionFeaturesHeader => '計劃功能';

  @override
  String get subscriptionCtaSubscribeNow => '立即訂閱';

  @override
  String get subscriptionCtaChangeSubscription => '更改訂閱';

  @override
  String get subscriptionCancelButton => '取消訂閱';

  @override
  String get subscriptionCancelConfirmTitle => '取消訂閱';

  @override
  String get subscriptionCancelConfirmMessage =>
      '確定要取消訂閱嗎？您將在當前計費週期結束後失去高級功能的訪問權限。';

  @override
  String get subscriptionCancelConfirmCancel => '保留訂閱';

  @override
  String get subscriptionCancelConfirmOk => '取消訂閱';

  @override
  String get billingMonthly => '按月計費';

  @override
  String get billingAnnually => '按年計費';

  @override
  String get trialBannerPrefix => '7天免費試用';

  @override
  String get trialBannerSuffix => '計劃';

  @override
  String get featureDailyTests => '每日快速測試';

  @override
  String get featurePaperPortfolios => '模擬交易組合';

  @override
  String get featureAutomation => '策略自動化總數';
}
