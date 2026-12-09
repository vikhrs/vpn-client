class AppConstants {
  AppConstants._();
  static const appName = 'SplendVPN';
  static const websiteUrl = 'https://splend-vpn.online';
  static const telegramBotUrl = 'https://t.me/splendvpnbot';
  static const subscriptionHost = 'splend-vpn.online';
  static const subscriptionPort = 2096;
  static const unsupportedSubscriptionMessage =
      'Ошибка: поддерживаются только официальные подписки SplendVPN';
  static const requestTimeout = Duration(seconds: 20);
  static const latencyTestUrl = 'https://cp.cloudflare.com/';
}
