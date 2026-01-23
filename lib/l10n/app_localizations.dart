import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(
      languageCode: 'zh',
      countryCode: 'HK',
      scriptCode: 'Hant',
    ),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'q-chat'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hot Stocks'**
  String get homeTitle;

  /// No description provided for @homeRegionHk.
  ///
  /// In en, this message translates to:
  /// **'Hong Kong'**
  String get homeRegionHk;

  /// No description provided for @homeRegionUs.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get homeRegionUs;

  /// No description provided for @homeDataTitle.
  ///
  /// In en, this message translates to:
  /// **'What data do you prefer?'**
  String get homeDataTitle;

  /// No description provided for @homeInputPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about a stock…'**
  String get homeInputPlaceholder;

  /// No description provided for @homeDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI-generated content is for reference only and does not constitute investment advice.'**
  String get homeDisclaimer;

  /// No description provided for @homeDailyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Daily attempts: {value}'**
  String homeDailyAttempts(String value);

  /// No description provided for @homeTagRsi.
  ///
  /// In en, this message translates to:
  /// **'RSI'**
  String get homeTagRsi;

  /// No description provided for @homeTagMacd.
  ///
  /// In en, this message translates to:
  /// **'MACD'**
  String get homeTagMacd;

  /// No description provided for @homeTagPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get homeTagPrice;

  /// No description provided for @homeTagVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get homeTagVolume;

  /// No description provided for @homeTagTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get homeTagTimer;

  /// No description provided for @homeTagTimeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Time of Day'**
  String get homeTagTimeOfDay;

  /// No description provided for @homeTagEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get homeTagEarnings;

  /// No description provided for @homeTagBollingerBands.
  ///
  /// In en, this message translates to:
  /// **'Bollinger Bands'**
  String get homeTagBollingerBands;

  /// No description provided for @homeTagActivePattern.
  ///
  /// In en, this message translates to:
  /// **'Active Pattern'**
  String get homeTagActivePattern;

  /// No description provided for @strategyCardFooter.
  ///
  /// In en, this message translates to:
  /// **'Evaluated every minute.'**
  String get strategyCardFooter;

  /// No description provided for @strategyActionQuickTest.
  ///
  /// In en, this message translates to:
  /// **'Quick Test'**
  String get strategyActionQuickTest;

  /// No description provided for @strategyActionLiveTrade.
  ///
  /// In en, this message translates to:
  /// **'Live Trade'**
  String get strategyActionLiveTrade;

  /// No description provided for @strategyActionPaperTrade.
  ///
  /// In en, this message translates to:
  /// **'Paper Trade'**
  String get strategyActionPaperTrade;

  /// No description provided for @strategyActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get strategyActionEdit;

  /// No description provided for @conditionBadgeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get conditionBadgeBuy;

  /// No description provided for @conditionBadgeSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get conditionBadgeSell;

  /// No description provided for @strategySharesOnlyFormat.
  ///
  /// In en, this message translates to:
  /// **'{count} shares'**
  String strategySharesOnlyFormat(int count);

  /// No description provided for @chartRecentPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Price Data for {stock}'**
  String chartRecentPriceTitle(String stock);

  /// No description provided for @technicalIndicatorTitle.
  ///
  /// In en, this message translates to:
  /// **'{stock}\'s Technical Indicators'**
  String technicalIndicatorTitle(String stock);

  /// No description provided for @supportResistanceTitle.
  ///
  /// In en, this message translates to:
  /// **'{stock}\'s Support & Resistance Levels'**
  String supportResistanceTitle(String stock);

  /// No description provided for @supportResistanceDefinitionLabel.
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get supportResistanceDefinitionLabel;

  /// No description provided for @supportResistanceDefinitionSupport.
  ///
  /// In en, this message translates to:
  /// **'A support level refers to the possible support that a stock price may encounter during a decline, at which point the price stops falling and stabilizes.'**
  String get supportResistanceDefinitionSupport;

  /// No description provided for @supportResistanceDefinitionResistance.
  ///
  /// In en, this message translates to:
  /// **'A resistance level refers to the price at which a stock price may encounter pressure during its upward trend, leading to a price reversal and decline.'**
  String get supportResistanceDefinitionResistance;

  /// No description provided for @supportResistanceResistanceLevel.
  ///
  /// In en, this message translates to:
  /// **'Resistance Level {level}'**
  String supportResistanceResistanceLevel(int level);

  /// No description provided for @supportResistanceSupportLevel.
  ///
  /// In en, this message translates to:
  /// **'Support Level {level}'**
  String supportResistanceSupportLevel(int level);

  /// No description provided for @authLoginOrSignUp.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up'**
  String get authLoginOrSignUp;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authLogin;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'My Email'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get authEmailHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'My Password'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authBackToSignUp.
  ///
  /// In en, this message translates to:
  /// **'Back to sign up'**
  String get authBackToSignUp;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get authInvalidEmail;

  /// No description provided for @authPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authPasswordEmpty;

  /// No description provided for @authServerError.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get authServerError;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get authTooManyRequests;

  /// No description provided for @authSendCodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send verification code.'**
  String get authSendCodeFailed;

  /// No description provided for @authLoginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Logged in successfully'**
  String get authLoginSuccess;

  /// No description provided for @authLoggedInStatus.
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get authLoggedInStatus;

  /// No description provided for @authNotLoggedInStatus.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get authNotLoggedInStatus;

  /// No description provided for @authOpenLinkStub.
  ///
  /// In en, this message translates to:
  /// **'Open link: {url} (not wired yet)'**
  String authOpenLinkStub(String url);

  /// No description provided for @authAgreementNeedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Please read and agree to the User Agreement and Privacy Policy first.'**
  String get authAgreementNeedConfirm;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get commonAgree;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// No description provided for @commonSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get commonSuccess;

  /// No description provided for @errorEmptyCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the verification code'**
  String get errorEmptyCode;

  /// No description provided for @errorEmptyPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter the password'**
  String get errorEmptyPassword;

  /// No description provided for @authCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up account'**
  String get authCardTitle;

  /// No description provided for @authCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock professional trades'**
  String get authCardSubtitle;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get authOr;

  /// No description provided for @authWeChat.
  ///
  /// In en, this message translates to:
  /// **'WeChat'**
  String get authWeChat;

  /// No description provided for @authGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get authGoogle;

  /// No description provided for @authFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get authFacebook;

  /// No description provided for @authApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get authApple;

  /// No description provided for @authAgreementPrefix.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to '**
  String get authAgreementPrefix;

  /// No description provided for @authAgreementAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get authAgreementAnd;

  /// No description provided for @authUserAgreement.
  ///
  /// In en, this message translates to:
  /// **'User Agreement'**
  String get authUserAgreement;

  /// No description provided for @authPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicy;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A 6-digit code has been sent to\n{email}. Please enter it within 30 minutes.'**
  String verifyEmailSubtitle(String email);

  /// No description provided for @verifyEmailCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get verifyEmailCodeLabel;

  /// No description provided for @verifyEmailNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get verifyEmailNext;

  /// No description provided for @verifyEmailNeed6Digits.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit code'**
  String get verifyEmailNeed6Digits;

  /// No description provided for @verifyEmailDidNotReceive.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get verifyEmailDidNotReceive;

  /// No description provided for @verifyEmailDidNotReceiveHint.
  ///
  /// In en, this message translates to:
  /// **'If you haven\'t received the code for a long time, please try again later or check your spam folder.'**
  String get verifyEmailDidNotReceiveHint;

  /// No description provided for @verifyEmailVerifySuccessStub.
  ///
  /// In en, this message translates to:
  /// **'Code verified'**
  String get verifyEmailVerifySuccessStub;

  /// No description provided for @verifyEmailCodeSentSeconds.
  ///
  /// In en, this message translates to:
  /// **'Sent {seconds}s'**
  String verifyEmailCodeSentSeconds(int seconds);

  /// No description provided for @verifyEmailGetCode.
  ///
  /// In en, this message translates to:
  /// **'Get Code'**
  String get verifyEmailGetCode;

  /// No description provided for @forgotPasswordMailboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordMailboxTitle;

  /// No description provided for @forgotPasswordMailboxDesc.
  ///
  /// In en, this message translates to:
  /// **'We will send a reset password email to you if a valid email address is found.\nPlease click on the link in the email to reset the password.'**
  String get forgotPasswordMailboxDesc;

  /// No description provided for @forgotPasswordBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get forgotPasswordBackToLogin;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Code & New Password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get resetPasswordCodePlaceholder;

  /// No description provided for @resetPasswordNewPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get resetPasswordNewPasswordPlaceholder;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully.'**
  String get resetPasswordSuccess;

  /// No description provided for @registerPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Password'**
  String get registerPasswordTitle;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get registerPasswordLabel;

  /// No description provided for @registerPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get registerPasswordHint;

  /// No description provided for @registerPasswordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'8-128 characters'**
  String get registerPasswordRuleLength;

  /// No description provided for @registerPasswordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'Contains a number'**
  String get registerPasswordRuleNumber;

  /// No description provided for @registerPasswordRuleUpper.
  ///
  /// In en, this message translates to:
  /// **'Contains an uppercase letter'**
  String get registerPasswordRuleUpper;

  /// No description provided for @registerPasswordNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get registerPasswordNext;

  /// No description provided for @registerPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid password'**
  String get registerPasswordInvalid;

  /// No description provided for @registerNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get registerNameTitle;

  /// No description provided for @registerNameFirst.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get registerNameFirst;

  /// No description provided for @registerNameLast.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get registerNameLast;

  /// No description provided for @registerNameNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get registerNameNext;

  /// No description provided for @registerErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Please try again.'**
  String get registerErrorFailed;

  /// No description provided for @registerSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get registerSuccessTitle;

  /// No description provided for @registerSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Your account has been created successfully.'**
  String get registerSuccessDesc;

  /// No description provided for @registerSuccessCta.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get registerSuccessCta;

  /// No description provided for @strategyAgentTitle.
  ///
  /// In en, this message translates to:
  /// **'Strategy Agent'**
  String get strategyAgentTitle;

  /// No description provided for @strategyEditFieldStrategyName.
  ///
  /// In en, this message translates to:
  /// **'Strategy Name'**
  String get strategyEditFieldStrategyName;

  /// No description provided for @strategyEditSectionAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get strategyEditSectionAssets;

  /// No description provided for @strategyEditFieldStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get strategyEditFieldStock;

  /// No description provided for @strategyEditPlaceholderSearchAssets.
  ///
  /// In en, this message translates to:
  /// **'Enter stock code or name to search...'**
  String get strategyEditPlaceholderSearchAssets;

  /// No description provided for @strategyEditFieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get strategyEditFieldQuantity;

  /// No description provided for @strategyEditPlaceholderEnterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get strategyEditPlaceholderEnterQuantity;

  /// No description provided for @strategyEditFieldShares.
  ///
  /// In en, this message translates to:
  /// **'shares'**
  String get strategyEditFieldShares;

  /// No description provided for @strategyConditionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter condition'**
  String get strategyConditionPlaceholder;

  /// No description provided for @strategyActionAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add Action'**
  String get strategyActionAdd;

  /// No description provided for @strategyActionBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get strategyActionBuy;

  /// No description provided for @strategyActionSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get strategyActionSell;

  /// No description provided for @strategyActionTakeProfit.
  ///
  /// In en, this message translates to:
  /// **'Take Profit'**
  String get strategyActionTakeProfit;

  /// No description provided for @strategyActionStopLoss.
  ///
  /// In en, this message translates to:
  /// **'Stop Loss'**
  String get strategyActionStopLoss;

  /// No description provided for @strategyEditErrorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save condition, please try again.'**
  String get strategyEditErrorSaveFailed;

  /// No description provided for @strategyEditAssetSharesFormat.
  ///
  /// In en, this message translates to:
  /// **'{quantity} shares {symbol}'**
  String strategyEditAssetSharesFormat(int quantity, String symbol);

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @strategyDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Strategy'**
  String get strategyDefaultName;

  /// No description provided for @strategyExecutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Run Strategy'**
  String get strategyExecutionTitle;

  /// No description provided for @strategyExecutionSectionPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get strategyExecutionSectionPortfolio;

  /// No description provided for @strategyExecutionSectionEstimatedMinCash.
  ///
  /// In en, this message translates to:
  /// **'Estimated Minimum Cash'**
  String get strategyExecutionSectionEstimatedMinCash;

  /// No description provided for @strategyExecutionDescBasedOnMarketPrices.
  ///
  /// In en, this message translates to:
  /// **'Based on current market prices'**
  String get strategyExecutionDescBasedOnMarketPrices;

  /// No description provided for @strategyExecutionSectionInitialCash.
  ///
  /// In en, this message translates to:
  /// **'Initial Cash'**
  String get strategyExecutionSectionInitialCash;

  /// No description provided for @strategyExecutionPlaceholderEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get strategyExecutionPlaceholderEnterAmount;

  /// No description provided for @strategyExecutionAccessibilitySwitchCurrency.
  ///
  /// In en, this message translates to:
  /// **'Switch currency'**
  String get strategyExecutionAccessibilitySwitchCurrency;

  /// No description provided for @strategyExecutionButtonRun.
  ///
  /// In en, this message translates to:
  /// **'Run Strategy'**
  String get strategyExecutionButtonRun;

  /// No description provided for @strategyExecutionWarningInsufficientForEstimatedRequired.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Initial cash is below estimated required {amount} {currency}. Strategy may not execute properly.'**
  String strategyExecutionWarningInsufficientForEstimatedRequired(
    String amount,
    String currency,
  );

  /// No description provided for @strategyExecutionWarningUnableToEstimate.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Unable to estimate required cash, please ensure sufficient funds.'**
  String get strategyExecutionWarningUnableToEstimate;

  /// No description provided for @strategyExecutionWarningInsufficientFundsAvailable.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Insufficient funds. Please reduce target amount or add funds. Available: {amount} {currency}'**
  String strategyExecutionWarningInsufficientFundsAvailable(
    String amount,
    String currency,
  );

  /// No description provided for @strategyExecutionLoadingCreatingStrategy.
  ///
  /// In en, this message translates to:
  /// **'Creating strategy...'**
  String get strategyExecutionLoadingCreatingStrategy;

  /// No description provided for @strategyExecutionSuccessCreated.
  ///
  /// In en, this message translates to:
  /// **'Strategy created successfully.'**
  String get strategyExecutionSuccessCreated;

  /// No description provided for @strategyExecutionErrorCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create strategy: {error}'**
  String strategyExecutionErrorCreateFailed(String error);

  /// No description provided for @portfolioSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Portfolio'**
  String get portfolioSelectTitle;

  /// No description provided for @portfolioBuyingPower.
  ///
  /// In en, this message translates to:
  /// **'Buying Power: '**
  String get portfolioBuyingPower;

  /// No description provided for @portfolioBuyingPowerAmount.
  ///
  /// In en, this message translates to:
  /// **'Buying Power: {amount} {currency}'**
  String portfolioBuyingPowerAmount(String amount, String currency);

  /// No description provided for @tabAIAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get tabAIAssistant;

  /// No description provided for @tabPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get tabPortfolio;

  /// No description provided for @tabOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get tabOrders;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @authRememberPassword.
  ///
  /// In en, this message translates to:
  /// **'Remember Password'**
  String get authRememberPassword;

  /// No description provided for @authAutoLogin.
  ///
  /// In en, this message translates to:
  /// **'Auto Login'**
  String get authAutoLogin;

  /// No description provided for @mySubscriptionPlan.
  ///
  /// In en, this message translates to:
  /// **'Subscription Plan'**
  String get mySubscriptionPlan;

  /// No description provided for @myLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get myLanguage;

  /// No description provided for @myTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get myTheme;

  /// No description provided for @myThemeAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get myThemeAutomatic;

  /// No description provided for @myThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get myThemeLight;

  /// No description provided for @myThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get myThemeDark;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get myAccount;

  /// No description provided for @myManagePassword.
  ///
  /// In en, this message translates to:
  /// **'Manage Password'**
  String get myManagePassword;

  /// No description provided for @myReferral.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get myReferral;

  /// No description provided for @myContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get myContactUs;

  /// No description provided for @myHelpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get myHelpCenter;

  /// No description provided for @myLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get myLogout;

  /// No description provided for @myLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get myLogoutConfirm;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get commonComingSoon;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get contactNamePlaceholder;

  /// No description provided for @contactEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactEmail;

  /// No description provided for @contactEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get contactEmailPlaceholder;

  /// No description provided for @contactMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get contactMessage;

  /// No description provided for @contactMessagePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your message (min 5 characters)'**
  String get contactMessagePlaceholder;

  /// No description provided for @contactSubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Message sent successfully!'**
  String get contactSubmitSuccess;

  /// No description provided for @contactSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message. Please try again.'**
  String get contactSubmitError;

  /// No description provided for @passwordChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get passwordChangeTitle;

  /// No description provided for @passwordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get passwordNew;

  /// No description provided for @passwordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get passwordConfirm;

  /// No description provided for @passwordPlaceholderCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get passwordPlaceholderCurrent;

  /// No description provided for @passwordPlaceholderNew.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get passwordPlaceholderNew;

  /// No description provided for @passwordPlaceholderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get passwordPlaceholderConfirm;

  /// No description provided for @passwordForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get passwordForgot;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'8-128 characters'**
  String get passwordRuleLength;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'At least 1 number'**
  String get passwordRuleNumber;

  /// No description provided for @passwordRuleUpper.
  ///
  /// In en, this message translates to:
  /// **'At least 1 uppercase letter'**
  String get passwordRuleUpper;

  /// No description provided for @passwordUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully'**
  String get passwordUpdatedSuccess;

  /// No description provided for @accountProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'Profile Picture'**
  String get accountProfilePicture;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// No description provided for @accountGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get accountGender;

  /// No description provided for @accountPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get accountPhone;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @referralLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Referral Link'**
  String get referralLinkTitle;

  /// No description provided for @referralShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get referralShare;

  /// No description provided for @referralGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate Code'**
  String get referralGenerate;

  /// No description provided for @referralCopied.
  ///
  /// In en, this message translates to:
  /// **'Referral link copied to clipboard'**
  String get referralCopied;

  /// No description provided for @referralHintLink.
  ///
  /// In en, this message translates to:
  /// **'Share your referral link with friends and earn rewards when they sign up.'**
  String get referralHintLink;

  /// No description provided for @referralVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee Verification'**
  String get referralVerifyTitle;

  /// No description provided for @referralPlaceholderCorporateEmail.
  ///
  /// In en, this message translates to:
  /// **'Corporate email address'**
  String get referralPlaceholderCorporateEmail;

  /// No description provided for @referralVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get referralVerify;

  /// No description provided for @referralHintVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify your corporate email to unlock employee benefits.'**
  String get referralHintVerify;

  /// No description provided for @subscriptionHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Your Experience'**
  String get subscriptionHeaderTitle;

  /// No description provided for @subscriptionFeaturesHeader.
  ///
  /// In en, this message translates to:
  /// **'Plan Features'**
  String get subscriptionFeaturesHeader;

  /// No description provided for @subscriptionCtaSubscribeNow.
  ///
  /// In en, this message translates to:
  /// **'Subscribe Now'**
  String get subscriptionCtaSubscribeNow;

  /// No description provided for @subscriptionCtaChangeSubscription.
  ///
  /// In en, this message translates to:
  /// **'Change Subscription'**
  String get subscriptionCtaChangeSubscription;

  /// No description provided for @subscriptionCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel Subscription'**
  String get subscriptionCancelButton;

  /// No description provided for @subscriptionCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Subscription'**
  String get subscriptionCancelConfirmTitle;

  /// No description provided for @subscriptionCancelConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel your subscription? You will lose access to premium features at the end of your billing period.'**
  String get subscriptionCancelConfirmMessage;

  /// No description provided for @subscriptionCancelConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep Subscription'**
  String get subscriptionCancelConfirmCancel;

  /// No description provided for @subscriptionCancelConfirmOk.
  ///
  /// In en, this message translates to:
  /// **'Cancel Subscription'**
  String get subscriptionCancelConfirmOk;

  /// No description provided for @billingMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get billingMonthly;

  /// No description provided for @billingAnnually.
  ///
  /// In en, this message translates to:
  /// **'Annually'**
  String get billingAnnually;

  /// No description provided for @trialBannerPrefix.
  ///
  /// In en, this message translates to:
  /// **'7 days free trial of'**
  String get trialBannerPrefix;

  /// No description provided for @trialBannerSuffix.
  ///
  /// In en, this message translates to:
  /// **'plan'**
  String get trialBannerSuffix;

  /// No description provided for @featureDailyTests.
  ///
  /// In en, this message translates to:
  /// **'Daily Tests'**
  String get featureDailyTests;

  /// No description provided for @featurePaperPortfolios.
  ///
  /// In en, this message translates to:
  /// **'Paper Portfolios'**
  String get featurePaperPortfolios;

  /// No description provided for @featureAutomation.
  ///
  /// In en, this message translates to:
  /// **'Automation Strategies'**
  String get featureAutomation;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script+country codes are specified.
  switch (locale.toString()) {
    case 'zh_Hant_HK':
      return AppLocalizationsZhHantHk();
  }

  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
