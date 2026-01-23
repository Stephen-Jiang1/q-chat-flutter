import 'endpoint.dart';
import 'http_method.dart';

/// API endpoints mirrored from iOS `Core/Networking/Endpoint.swift`.
///
/// NOTE: Request body is provided by callers (same pattern as iOS `APIClient.request(..., body:)`).
class Api {
  // Auth & Account
  static Endpoint login() => const Endpoint(path: '/account/login', method: HttpMethod.post, requiresAuth: false);
  static Endpoint emailAuth() => const Endpoint(path: '/account/email-auth', method: HttpMethod.post, requiresAuth: false);
  static Endpoint handleOAuth() => const Endpoint(path: '/account/handle-oauth', method: HttpMethod.post, requiresAuth: false);
  static Endpoint register() => const Endpoint(path: '/account/register', method: HttpMethod.post, requiresAuth: false);

  static Endpoint sendCode({required String email, String? purpose}) => Endpoint(
        path: '/account/send-code',
        method: HttpMethod.get,
        requiresAuth: false,
        queryParameters: {
          'email': email,
          if (purpose != null) 'purpose': purpose,
        },
      );

  static Endpoint verifyCode({required String email, required String code}) => Endpoint(
        path: '/account/verify-code',
        method: HttpMethod.get,
        requiresAuth: false,
        queryParameters: {'email': email, 'code': code},
      );

  static Endpoint userInfo() => const Endpoint(path: '/account/user-info', method: HttpMethod.post, requiresAuth: true);
  static Endpoint userInfoById() => const Endpoint(path: '/user/user-info', method: HttpMethod.post, requiresAuth: true);
  static Endpoint logout() => const Endpoint(path: '/account/logout', method: HttpMethod.post, requiresAuth: true);
  static Endpoint refreshToken() => const Endpoint(path: '/account/refresh-token', method: HttpMethod.post, requiresAuth: false);
  static Endpoint changePassword() => const Endpoint(path: '/account/change-password', method: HttpMethod.post, requiresAuth: true);
  static Endpoint updatePassword() => const Endpoint(path: '/account/update-password', method: HttpMethod.post, requiresAuth: true);
  static Endpoint resetPassword() => const Endpoint(path: '/account/reset-password', method: HttpMethod.post, requiresAuth: false);
  static Endpoint resetPasswordUpdate() => const Endpoint(path: '/account/update-password', method: HttpMethod.post, requiresAuth: false);

  // Chat
  static Endpoint chatNew() => const Endpoint(path: '/chat/new', method: HttpMethod.post, requiresAuth: true);
  static Endpoint chatMessage() => const Endpoint(path: '/chat/message', method: HttpMethod.post, requiresAuth: true);
  static Endpoint chatMessageStream() => const Endpoint(path: '/chat/message-stream', method: HttpMethod.post, requiresAuth: true);
  static Endpoint chatHistory({required int page, required int limit}) => Endpoint(
        path: '/chat/history',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {'page': '$page', 'limit': '$limit'},
      );

  // Stocks
  static Endpoint stockDetail({required String symbol}) => Endpoint(
        path: '/stocks/$symbol',
        method: HttpMethod.get,
        requiresAuth: true,  // 对齐iOS：需要认证
      );

  static Endpoint stockPrices({
    required String exchange,
    required String symbols,
    required String interval,
    required String start,
    required String end,
  }) =>
      Endpoint(
        path: '/stocks/prices',
        method: HttpMethod.get,
        requiresAuth: true,  // 对齐iOS：需要认证
        queryParameters: {
          'exchange': exchange,
          'symbols': symbols,
          'interval': interval,
          'start': start,
          'end': end,
        },
      );

  static Endpoint stockPrice({required String symbols}) => Endpoint(
        path: '/stocks/price',
        method: HttpMethod.get,
        requiresAuth: true,  // 对齐iOS：需要认证
        queryParameters: {'symbols': symbols},
      );

  static Endpoint stockSessionsRange({required String market, required String start, required String end}) => Endpoint(
        path: '/stocks/sessions-range',
        method: HttpMethod.get,
        requiresAuth: false,
        queryParameters: {'market': market, 'start': start, 'end': end},
      );

  static Endpoint searchStocks({required String query}) => Endpoint(
        path: '/stocks/search',
        method: HttpMethod.get,
        requiresAuth: true,  // 对齐iOS：需要认证
        queryParameters: {'query': query},
      );

  // Strategy / Portfolio
  static Endpoint strategiesList({required int page, required int limit}) => Endpoint(
        path: '/strategy/list',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {'page': '$page', 'limit': '$limit'},
      );

  static Endpoint strategy({
    String? strategyId,
    String? mode,
    String? strategylets,
    String? portfolioId,
    String? status,
  }) =>
      Endpoint(
        path: '/strategy',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {
          if (strategyId != null && strategyId.isNotEmpty) 'strategyId': strategyId,
          if (mode != null && mode.isNotEmpty) 'mode': mode,
          if (strategylets != null && strategylets.isNotEmpty) 'strategylets': strategylets,
          if (portfolioId != null && portfolioId.isNotEmpty) 'portfolioId': portfolioId,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );

  static Endpoint strategyPortfolio({String? mode, String? type, List<String>? fields}) => Endpoint(
        path: '/strategy/portfolio',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {
          if (mode != null && mode.isNotEmpty) 'mode': mode,
          if (type != null && type.isNotEmpty) 'type': type,
          if (fields != null && fields.isNotEmpty) 'fields': fields.join(','),
        },
      );

  static Endpoint strategyPortfolioDetail({required String portfolioId}) => Endpoint(
        path: '/strategy/portfolio/$portfolioId',
        method: HttpMethod.get,
        requiresAuth: true,
      );

  static Endpoint strategyPortfolioStrategies({required String portfolioId, List<String>? fields}) => Endpoint(
        path: '/strategy/portfolio/$portfolioId/strategy',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {
          if (fields != null && fields.isNotEmpty) 'fields': fields.join(','),
        },
      );

  static Endpoint strategyPortfolioPerformance({required String portfolioId}) => Endpoint(
        path: '/strategy/portfolio/$portfolioId/strategy-performance',
        method: HttpMethod.get,
        requiresAuth: true,
      );

  static Endpoint orderHistory({
    String? strategyId,
    String? execId,
    String? mode,
    int? limit,
    int? page,
    String? portfolioId,
  }) =>
      Endpoint(
        path: '/order/history',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {
          if (strategyId != null && strategyId.isNotEmpty) 'strategyId': strategyId,
          if (execId != null && execId.isNotEmpty) 'execId': execId,
          if (mode != null && mode.isNotEmpty) 'mode': mode,
          if (limit != null) 'limit': '$limit',
          if (page != null) 'page': '$page',
          if (portfolioId != null && portfolioId.isNotEmpty) 'portfolioId': portfolioId,
        },
      );

  static Endpoint strategyHoldingAsset({
    required String strategyId,
    int? page,
    String? mode,
    String? sort,
    int? pageSize,
  }) =>
      Endpoint(
        path: '/strategy/$strategyId/holding_asset',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {
          if (page != null) 'page': '$page',
          if (mode != null && mode.isNotEmpty) 'mode': mode,
          if (sort != null && sort.isNotEmpty) 'sort': sort,
          if (pageSize != null) 'pageSize': '$pageSize',
        },
      );

  static Endpoint strategyStop({required String strategyId}) => Endpoint(
        path: '/strategy/$strategyId',
        method: HttpMethod.post,
        requiresAuth: true,
      );

  static Endpoint strategyDelete({required String strategyId}) => Endpoint(
        path: '/strategy/delete/$strategyId',
        method: HttpMethod.post,
        requiresAuth: true,
      );

  static Endpoint updateStrategy({required String strategyId}) => Endpoint(
        path: '/strategy/$strategyId',
        method: HttpMethod.post,
        requiresAuth: true,
      );

  static Endpoint createStrategy() => const Endpoint(path: '/strategy', method: HttpMethod.post, requiresAuth: true);
  static Endpoint createStrategyBatch() => const Endpoint(path: '/strategy/batch', method: HttpMethod.post, requiresAuth: true);
  static Endpoint analyseStrategyCondition() => const Endpoint(path: '/strategy/analyseCondition', method: HttpMethod.post, requiresAuth: true);
  static Endpoint backtestStream() => const Endpoint(path: '/strategy/backtest-stream', method: HttpMethod.post, requiresAuth: true);
  static Endpoint strategyTemplateStrategy({required String templateId}) => Endpoint(
        path: '/strategy/template/$templateId',
        method: HttpMethod.get,
        requiresAuth: true,
      );

  // Common
  static Endpoint pageConfig({required String page, required String configId}) => Endpoint(
        path: '/common/page-config',
        method: HttpMethod.get,
        requiresAuth: false,
        queryParameters: {'page': page, 'configId': configId},
      );

  // Payment
  static Endpoint paymentCreateRecurringPlan() => const Endpoint(path: '/payment/create-recurring-plan', method: HttpMethod.post, requiresAuth: true);
  static Endpoint paymentCreateOneTime() => const Endpoint(path: '/subscription/one-time/create', method: HttpMethod.post, requiresAuth: true);
  static Endpoint paymentQueryOrder() => const Endpoint(path: '/payment/query-payment-order', method: HttpMethod.post, requiresAuth: true);
  static Endpoint paymentCustomerWalletLink() => const Endpoint(path: '/payment/customer-wallet-link', method: HttpMethod.post, requiresAuth: true);
  static Endpoint subscriptionChangePlan() => const Endpoint(path: '/subscription/change-plan', method: HttpMethod.post, requiresAuth: true);
  static Endpoint iapVerifyReceipt() => const Endpoint(path: '/payment/iap/verify', method: HttpMethod.post, requiresAuth: true);

  // Subscription
  static Endpoint planInfos({String? userId}) => Endpoint(
        path: '/common/get-plan-infos',
        method: HttpMethod.get,
        requiresAuth: false,
        queryParameters: {
          if (userId != null && userId.isNotEmpty) 'userId': userId,
        },
      );

  static Endpoint subscriptionCurrent() => const Endpoint(path: '/subscription/current', method: HttpMethod.post, requiresAuth: true);
  static Endpoint subscriptionCancel() => const Endpoint(path: '/subscription/cancel', method: HttpMethod.post, requiresAuth: true);
  static Endpoint subscriptionResubscribe() => const Endpoint(path: '/subscription/resubscribe', method: HttpMethod.post, requiresAuth: true);

  // Referral
  static Endpoint referralGenerateCode() => const Endpoint(path: '/referral/generate-code', method: HttpMethod.post, requiresAuth: true);

  // Employee verification
  static Endpoint employeeRequestVerification() => const Endpoint(path: '/employee/request-verification', method: HttpMethod.post, requiresAuth: true);
  static Endpoint employeeVerify({required String code, required String email}) => Endpoint(
        path: '/employee/verify',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {'code': code, 'email': email},
      );
  static Endpoint employeeUpdate() => const Endpoint(path: '/employee/update', method: HttpMethod.post, requiresAuth: true);

  // Support
  static Endpoint supportMessage() => const Endpoint(path: '/support/message', method: HttpMethod.post, requiresAuth: false);

  // Templates
  static Endpoint strategyTemplates({String? locale, int? limit}) => Endpoint(
        path: '/strategys',
        method: HttpMethod.get,
        requiresAuth: false,
        queryParameters: {
          'draft': 'true',
          if (locale != null && locale.isNotEmpty) 'locale': locale,
          if (limit != null) 'limit': '$limit',
        },
      );

  static Endpoint strategyTemplateDetail({required String templateId}) => Endpoint(
        path: '/strategys/$templateId',
        method: HttpMethod.get,
        requiresAuth: false,
      );

  // Broker
  static Endpoint brokerAccounts() => const Endpoint(path: '/broker/accounts', method: HttpMethod.get, requiresAuth: true);

  // User limits
  static Endpoint usageLimits() => const Endpoint(path: '/user/usage-limits', method: HttpMethod.get, requiresAuth: true);

  // User profile
  static Endpoint updateUserInfo() => const Endpoint(path: '/user/update-user-info', method: HttpMethod.post, requiresAuth: true);

  // Mimic (Strategy Marketplace)
  static Endpoint strategyMarketplaceListedStrategy() => const Endpoint(
        path: '/strategy-marketplace/listed-strategy',
        method: HttpMethod.get,
        requiresAuth: true,
      );

  static Endpoint strategyMarketplaceTraderInfo() => const Endpoint(
        path: '/strategy-marketplace/user/master',
        method: HttpMethod.get,
        requiresAuth: true,
      );

  static Endpoint strategyMarketplacePerformance({required String strategyId, String? type}) => Endpoint(
        path: '/strategy-marketplace/strategy/$strategyId/performance',
        method: HttpMethod.get,
        requiresAuth: true,
        queryParameters: {
          if (type != null && type.isNotEmpty) 'type': type,
        },
      );

  static Endpoint strategyMarketplaceSubscribe() => const Endpoint(
        path: '/strategy-marketplace/subscribe-strategy',
        method: HttpMethod.post,
        requiresAuth: true,
      );

  static Endpoint strategyMarketplaceUnsubscribe({required String strategyId}) => Endpoint(
        path: '/strategy-marketplace/unsubscribe-strategy/$strategyId',
        method: HttpMethod.delete,
        requiresAuth: true,
      );
}
