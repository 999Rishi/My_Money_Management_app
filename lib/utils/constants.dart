class AppConstants {
  // App Info
  static const String appName = 'Money POV';
  static const String appVersion = '1.0.0';

  // Database
  static const String transactionsBox = 'transactions';
  static const String categoriesBox = 'categories';
  static const String budgetsBox = 'budgets';
  static const String notesBox = 'notes';
  static const String settingsBox = 'settings';

  // Settings Keys
  static const String themeKey = 'theme_mode';
  static const String currencyKey = 'currency';
  static const String pinKey = 'user_pin';
  static const String biometricKey = 'biometric_enabled';
  static const String firstLaunchKey = 'first_launch';

  // Payment Methods
  static const List<String> paymentMethods = [
    'Cash',
    'Credit Card',
    'Debit Card',
    'UPI',
    'Bank Transfer',
    'E-Wallet',
    'Other',
  ];

  // Budget Periods
  static const List<String> budgetPeriods = [
    'daily',
    'weekly',
    'monthly',
    'yearly',
  ];

  // Transaction Types
  static const String typeIncome = 'income';
  static const String typeExpense = 'expense';

  // Date Formats
  static const String dateFormat = 'dd MMM yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'dd MMM yyyy, hh:mm a';

  // Currencies
  static const Map<String, String> currencies = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'INR': '₹',
    'JPY': '¥',
    'CNY': '¥',
    'AUD': 'A\$',
    'CAD': 'C\$',
  };

  // Default Currency
  static const String defaultCurrency = 'USD';
}
