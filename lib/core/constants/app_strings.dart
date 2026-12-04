abstract final class AppStrings {
  static const String appTitle = 'Orbit Mutual Fund';
  static const String brandSubtitle = 'Personal Investment Tracker';

  // logins
  static const String loginTitle = 'Welcome to Orbit';
  static const String loginSubtitle =
      'Sign in to track your mutual fund portfolio, SIPs, and returns.';
  static const String usernameLabel = 'Username';
  static const String usernameHint = 'e.g. demo.investor';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter your password';
  static const String loginButton = 'Sign In';
  static const String errUsernameEmpty = 'Please enter your username';
  static const String errUsernameLength = 'Username must be 4–30 characters';
  static const String errUsernameChars =
      'Username can contain only letters, numbers, . and _';
  static const String errPasswordEmpty = 'Please enter your password';
  static const String errPasswordLength =
      'Password must be at least 8 characters';
  static const String errInvalidCredentials = 'Invalid username or password';

  // errosr
  static const String errNoInternet =
      'No internet connection. Please check your network and try again.';
  static const String errTimeout =
      'The request timed out. Please try again in a moment.';
  static const String errServer =
      'Our servers are temporarily unavailable. Please try again later.';
  static const String errUnexpected =
      'Something went wrong while loading data. Please try again.';
  static const String retry = 'Retry';

  // botton tab
  static const String navHome = 'Home';
  static const String navPortfolio = 'Portfolio';
  static const String navCalculator = 'Calculator';

  // home dash
  static const String portfolioSummaryTitle = 'Portfolio Summary';
  static const String viewPortfolio = 'View Portfolio';
  static const String quickActionsTitle = 'Quick Actions';
  static const String comingSoonSuffix = 'is coming soon.';
  static const String assetAllocationTitle = 'Asset Allocation';
  static const String noAllocationData = 'No asset allocation data available.';
  static const String mySipsTitle = 'My SIPs';
  static const String noActiveSips = 'You have no active SIPs';
  static const String startSipCalculator = 'Plan a SIP in Calculator';
  static const String recentTransactionsTitle = 'Recent Transactions';
  static const String viewAll = 'View All';

  //  transaciton
  static const String transactionHistoryTitle = 'Transaction History';
  static const String transactionDetailsTitle = 'Transaction Details';
  static const String noTransactionsYet = 'No transactions yet';
  static const String awaitingAllotment = 'Awaiting allotment';
  static const String endOfList = 'You have reached the end of transactions';
  static const String transactionNotFound =
      'We could not find details for this transaction.';

  // portfolio details
  static const String portfolioTitle = 'My Portfolio';
  static const String noInvestmentsYet = "You don't have any investments yet";
  static const String schemeDetailsTitle = 'Scheme Details';
  static const String schemeNotFound =
      'We could not find details for this scheme or folio.';

  // calculator
  static const String calculatorTitle = 'Returns Calculator';
  static const String calculatorDisclaimer =
      'Calculations are estimates for illustration only. Mutual fund returns are not guaranteed.';
}
