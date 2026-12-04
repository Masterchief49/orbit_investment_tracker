abstract final class ApiConstants {
  static const String baseUrl = 'https://api.orbitmutualfund.mock/v1';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String dashboardSummary = '/portfolio/summary';
  static const String portfolioHoldings = '/portfolio/holdings';
  static const String schemeDetails = '/portfolio/schemes';
  static const String transactions = '/transactions';
  static const String activeSips = '/sips/active';

  static const int defaultTransactionPageSize = 10;
}
