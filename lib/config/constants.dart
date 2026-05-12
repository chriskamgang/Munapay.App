class AppConstants {
  static const String appName = 'MunaPay';
  static const String currency = 'FCFA';

  // Camtel prefixes
  static const List<String> camtelPrefixes = [
    '233', '222', '223', '242', '243',
    '620', '621', '622', '623', '624', '625', '626', '627', '628', '629',
  ];

  // Quick amount buttons
  static const List<int> quickAmounts = [
    100, 200, 500, 1000, 2000, 5000,
  ];

  // API base URL (to be configured when backend is ready)
  static const String apiBaseUrl = 'https://api.munapay.cm';
}
