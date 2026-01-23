// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'q-chat';

  @override
  String get homeTitle => 'Hot Stocks';

  @override
  String get homeRegionHk => 'Hong Kong';

  @override
  String get homeRegionUs => 'United States';

  @override
  String get homeDataTitle => 'What data do you prefer?';

  @override
  String get homeInputPlaceholder => 'Ask anything about a stock…';

  @override
  String get homeDisclaimer =>
      'AI-generated content is for reference only and does not constitute investment advice.';

  @override
  String homeDailyAttempts(String value) {
    return 'Daily attempts: $value';
  }

  @override
  String get homeTagRsi => 'RSI';

  @override
  String get homeTagMacd => 'MACD';

  @override
  String get homeTagPrice => 'Price';

  @override
  String get homeTagVolume => 'Volume';

  @override
  String get homeTagTimer => 'Timer';

  @override
  String get homeTagTimeOfDay => 'Time of Day';

  @override
  String get homeTagEarnings => 'Earnings';

  @override
  String get homeTagBollingerBands => 'Bollinger Bands';

  @override
  String get homeTagActivePattern => 'Active Pattern';

  @override
  String get strategyCardFooter => 'Evaluated every minute.';

  @override
  String get strategyActionQuickTest => 'Quick Test';

  @override
  String get strategyActionLiveTrade => 'Live Trade';

  @override
  String get strategyActionPaperTrade => 'Paper Trade';

  @override
  String get strategyActionEdit => 'Edit';

  @override
  String get conditionBadgeBuy => 'Buy';

  @override
  String get conditionBadgeSell => 'Sell';

  @override
  String strategySharesOnlyFormat(int count) {
    return '$count shares';
  }

  @override
  String chartRecentPriceTitle(String stock) {
    return 'Recent Price Data for $stock';
  }

  @override
  String technicalIndicatorTitle(String stock) {
    return '$stock\'s Technical Indicators';
  }

  @override
  String supportResistanceTitle(String stock) {
    return '$stock\'s Support & Resistance Levels';
  }

  @override
  String get supportResistanceDefinitionLabel => 'Definition';

  @override
  String get supportResistanceDefinitionSupport =>
      'A support level refers to the possible support that a stock price may encounter during a decline, at which point the price stops falling and stabilizes.';

  @override
  String get supportResistanceDefinitionResistance =>
      'A resistance level refers to the price at which a stock price may encounter pressure during its upward trend, leading to a price reversal and decline.';

  @override
  String supportResistanceResistanceLevel(int level) {
    return 'Resistance Level $level';
  }

  @override
  String supportResistanceSupportLevel(int level) {
    return 'Support Level $level';
  }

  @override
  String get authLoginOrSignUp => 'Log in or sign up';

  @override
  String get authLogin => 'Log In';

  @override
  String get authEmailLabel => 'My Email';

  @override
  String get authEmailHint => 'Enter your email address';

  @override
  String get authPasswordLabel => 'My Password';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authBackToSignUp => 'Back to sign up';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authInvalidEmail => 'Please enter a valid email';

  @override
  String get authPasswordEmpty => 'Please enter your password';

  @override
  String get authServerError => 'Server error';

  @override
  String get authTooManyRequests =>
      'Too many requests. Please try again later.';

  @override
  String get authSendCodeFailed => 'Failed to send verification code.';

  @override
  String get authLoginSuccess => 'Logged in successfully';

  @override
  String get authLoggedInStatus => 'Logged in';

  @override
  String get authNotLoggedInStatus => 'Not logged in';

  @override
  String authOpenLinkStub(String url) {
    return 'Open link: $url (not wired yet)';
  }

  @override
  String get authAgreementNeedConfirm =>
      'Please read and agree to the User Agreement and Privacy Policy first.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonAgree => 'Agree';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSubmit => 'Submit';

  @override
  String get commonSuccess => 'Success';

  @override
  String get errorEmptyCode => 'Please enter the verification code';

  @override
  String get errorEmptyPassword => 'Please enter the password';

  @override
  String get authCardTitle => 'Log in or sign up account';

  @override
  String get authCardSubtitle => 'Unlock professional trades';

  @override
  String get authOr => 'OR';

  @override
  String get authWeChat => 'WeChat';

  @override
  String get authGoogle => 'Google';

  @override
  String get authFacebook => 'Facebook';

  @override
  String get authApple => 'Apple';

  @override
  String get authAgreementPrefix => 'I have read and agree to ';

  @override
  String get authAgreementAnd => ' and ';

  @override
  String get authUserAgreement => 'User Agreement';

  @override
  String get authPrivacyPolicy => 'Privacy Policy';

  @override
  String get verifyEmailTitle => 'Verify Email';

  @override
  String verifyEmailSubtitle(String email) {
    return 'A 6-digit code has been sent to\n$email. Please enter it within 30 minutes.';
  }

  @override
  String get verifyEmailCodeLabel => 'Verification Code';

  @override
  String get verifyEmailNext => 'Next';

  @override
  String get verifyEmailNeed6Digits => 'Please enter the 6-digit code';

  @override
  String get verifyEmailDidNotReceive => 'Didn\'t receive the code?';

  @override
  String get verifyEmailDidNotReceiveHint =>
      'If you haven\'t received the code for a long time, please try again later or check your spam folder.';

  @override
  String get verifyEmailVerifySuccessStub => 'Code verified';

  @override
  String verifyEmailCodeSentSeconds(int seconds) {
    return 'Sent ${seconds}s';
  }

  @override
  String get verifyEmailGetCode => 'Get Code';

  @override
  String get forgotPasswordMailboxTitle => 'Forgot Password';

  @override
  String get forgotPasswordMailboxDesc =>
      'We will send a reset password email to you if a valid email address is found.\nPlease click on the link in the email to reset the password.';

  @override
  String get forgotPasswordBackToLogin => 'Back to Login';

  @override
  String get resetPasswordTitle => 'Enter Code & New Password';

  @override
  String get resetPasswordCodePlaceholder => 'Verification Code';

  @override
  String get resetPasswordNewPasswordPlaceholder => 'New Password';

  @override
  String get resetPasswordSuccess => 'Password reset successfully.';

  @override
  String get registerPasswordTitle => 'Create Password';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerPasswordHint => 'Enter your password';

  @override
  String get registerPasswordRuleLength => '8-128 characters';

  @override
  String get registerPasswordRuleNumber => 'Contains a number';

  @override
  String get registerPasswordRuleUpper => 'Contains an uppercase letter';

  @override
  String get registerPasswordNext => 'Next';

  @override
  String get registerPasswordInvalid => 'Please enter a valid password';

  @override
  String get registerNameTitle => 'Your Name';

  @override
  String get registerNameFirst => 'First Name';

  @override
  String get registerNameLast => 'Last Name';

  @override
  String get registerNameNext => 'Next';

  @override
  String get registerErrorFailed => 'Registration failed. Please try again.';

  @override
  String get registerSuccessTitle => 'You\'re all set';

  @override
  String get registerSuccessDesc =>
      'Your account has been created successfully.';

  @override
  String get registerSuccessCta => 'Start';

  @override
  String get strategyAgentTitle => 'Strategy Agent';

  @override
  String get strategyEditFieldStrategyName => 'Strategy Name';

  @override
  String get strategyEditSectionAssets => 'Assets';

  @override
  String get strategyEditFieldStock => 'Stock';

  @override
  String get strategyEditPlaceholderSearchAssets =>
      'Enter stock code or name to search...';

  @override
  String get strategyEditFieldQuantity => 'Quantity';

  @override
  String get strategyEditPlaceholderEnterQuantity => 'Enter quantity';

  @override
  String get strategyEditFieldShares => 'shares';

  @override
  String get strategyConditionPlaceholder => 'Enter condition';

  @override
  String get strategyActionAdd => '+ Add Action';

  @override
  String get strategyActionBuy => 'Buy';

  @override
  String get strategyActionSell => 'Sell';

  @override
  String get strategyActionTakeProfit => 'Take Profit';

  @override
  String get strategyActionStopLoss => 'Stop Loss';

  @override
  String get strategyEditErrorSaveFailed =>
      'Failed to save condition, please try again.';

  @override
  String strategyEditAssetSharesFormat(int quantity, String symbol) {
    return '$quantity shares $symbol';
  }

  @override
  String get commonSave => 'Save';

  @override
  String get commonNext => 'Next';

  @override
  String get strategyDefaultName => 'Strategy';

  @override
  String get strategyExecutionTitle => 'Run Strategy';

  @override
  String get strategyExecutionSectionPortfolio => 'Portfolio';

  @override
  String get strategyExecutionSectionEstimatedMinCash =>
      'Estimated Minimum Cash';

  @override
  String get strategyExecutionDescBasedOnMarketPrices =>
      'Based on current market prices';

  @override
  String get strategyExecutionSectionInitialCash => 'Initial Cash';

  @override
  String get strategyExecutionPlaceholderEnterAmount => 'Enter amount';

  @override
  String get strategyExecutionAccessibilitySwitchCurrency => 'Switch currency';

  @override
  String get strategyExecutionButtonRun => 'Run Strategy';

  @override
  String strategyExecutionWarningInsufficientForEstimatedRequired(
    String amount,
    String currency,
  ) {
    return '⚠️ Initial cash is below estimated required $amount $currency. Strategy may not execute properly.';
  }

  @override
  String get strategyExecutionWarningUnableToEstimate =>
      '⚠️ Unable to estimate required cash, please ensure sufficient funds.';

  @override
  String strategyExecutionWarningInsufficientFundsAvailable(
    String amount,
    String currency,
  ) {
    return '⚠️ Insufficient funds. Please reduce target amount or add funds. Available: $amount $currency';
  }

  @override
  String get strategyExecutionLoadingCreatingStrategy => 'Creating strategy...';

  @override
  String get strategyExecutionSuccessCreated =>
      'Strategy created successfully.';

  @override
  String strategyExecutionErrorCreateFailed(String error) {
    return 'Failed to create strategy: $error';
  }

  @override
  String get portfolioSelectTitle => 'Select Portfolio';

  @override
  String get portfolioBuyingPower => 'Buying Power: ';

  @override
  String portfolioBuyingPowerAmount(String amount, String currency) {
    return 'Buying Power: $amount $currency';
  }

  @override
  String get tabAIAssistant => 'AI Assistant';

  @override
  String get tabPortfolio => 'Portfolio';

  @override
  String get tabOrders => 'Orders';

  @override
  String get tabProfile => 'Profile';

  @override
  String get authRememberPassword => 'Remember Password';

  @override
  String get authAutoLogin => 'Auto Login';

  @override
  String get mySubscriptionPlan => 'Subscription Plan';

  @override
  String get myLanguage => 'Language';

  @override
  String get myTheme => 'Theme';

  @override
  String get myThemeAutomatic => 'Automatic';

  @override
  String get myThemeLight => 'Light';

  @override
  String get myThemeDark => 'Dark';

  @override
  String get myAccount => 'Account';

  @override
  String get myManagePassword => 'Manage Password';

  @override
  String get myReferral => 'Referral';

  @override
  String get myContactUs => 'Contact Us';

  @override
  String get myHelpCenter => 'Help Center';

  @override
  String get myLogout => 'Log Out';

  @override
  String get myLogoutConfirm => 'Are you sure you want to log out?';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonComingSoon => 'Coming Soon';

  @override
  String get contactName => 'Name';

  @override
  String get contactNamePlaceholder => 'Enter your name';

  @override
  String get contactEmail => 'Email';

  @override
  String get contactEmailPlaceholder => 'Enter your email';

  @override
  String get contactMessage => 'Message';

  @override
  String get contactMessagePlaceholder =>
      'Enter your message (min 5 characters)';

  @override
  String get contactSubmitSuccess => 'Message sent successfully!';

  @override
  String get contactSubmitError => 'Failed to send message. Please try again.';

  @override
  String get passwordChangeTitle => 'Change Password';

  @override
  String get passwordCurrent => 'Current Password';

  @override
  String get passwordNew => 'New Password';

  @override
  String get passwordConfirm => 'Confirm Password';

  @override
  String get passwordPlaceholderCurrent => 'Enter current password';

  @override
  String get passwordPlaceholderNew => 'Enter new password';

  @override
  String get passwordPlaceholderConfirm => 'Confirm new password';

  @override
  String get passwordForgot => 'Forgot Password?';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get passwordRuleLength => '8-128 characters';

  @override
  String get passwordRuleNumber => 'At least 1 number';

  @override
  String get passwordRuleUpper => 'At least 1 uppercase letter';

  @override
  String get passwordUpdatedSuccess => 'Password updated successfully';

  @override
  String get accountProfilePicture => 'Profile Picture';

  @override
  String get accountName => 'Name';

  @override
  String get accountGender => 'Gender';

  @override
  String get accountPhone => 'Phone';

  @override
  String get accountEmail => 'Email';

  @override
  String get referralLinkTitle => 'Your Referral Link';

  @override
  String get referralShare => 'Share';

  @override
  String get referralGenerate => 'Generate Code';

  @override
  String get referralCopied => 'Referral link copied to clipboard';

  @override
  String get referralHintLink =>
      'Share your referral link with friends and earn rewards when they sign up.';

  @override
  String get referralVerifyTitle => 'Employee Verification';

  @override
  String get referralPlaceholderCorporateEmail => 'Corporate email address';

  @override
  String get referralVerify => 'Verify';

  @override
  String get referralHintVerify =>
      'Verify your corporate email to unlock employee benefits.';

  @override
  String get subscriptionHeaderTitle => 'Upgrade Your Experience';

  @override
  String get subscriptionFeaturesHeader => 'Plan Features';

  @override
  String get subscriptionCtaSubscribeNow => 'Subscribe Now';

  @override
  String get subscriptionCtaChangeSubscription => 'Change Subscription';

  @override
  String get subscriptionCancelButton => 'Cancel Subscription';

  @override
  String get subscriptionCancelConfirmTitle => 'Cancel Subscription';

  @override
  String get subscriptionCancelConfirmMessage =>
      'Are you sure you want to cancel your subscription? You will lose access to premium features at the end of your billing period.';

  @override
  String get subscriptionCancelConfirmCancel => 'Keep Subscription';

  @override
  String get subscriptionCancelConfirmOk => 'Cancel Subscription';

  @override
  String get billingMonthly => 'Monthly';

  @override
  String get billingAnnually => 'Annually';

  @override
  String get trialBannerPrefix => '7 days free trial of';

  @override
  String get trialBannerSuffix => 'plan';

  @override
  String get featureDailyTests => 'Daily Tests';

  @override
  String get featurePaperPortfolios => 'Paper Portfolios';

  @override
  String get featureAutomation => 'Automation Strategies';
}
