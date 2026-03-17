class ApiConfig {
  // Base URL for the API
  // Change this to your server's IP address or domain
  static const String baseUrl = 'https://aladin-7tz5.onrender.com';

  // Auth endpoints
  static const String registerEndpoint = '/auth/register';
  static const String verifyEmailEndpoint = '/auth/verify-email';
  static const String resendVerificationEndpoint = '/auth/resend-verification';
  static const String loginEndpoint = '/auth/login';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String resetPasswordEndpoint = '/auth/reset-password';
  static const String updateProfileEndpoint = '/auth/update-profile';

  // Goods endpoints
  static const String goodsEndpoint = '/api/goods';
  static String goodsSearchEndpoint(String query) =>
      '/api/goods/search?q=$query';
  static String goodsByCategoryEndpoint(String category) =>
      '/api/goods/category/$category';
  static String goodsByIdEndpoint(String id) => '/api/goods/$id';

  // Orders endpoints
  static const String ordersEndpoint = '/api/orders';
  static String orderByIdEndpoint(String id) => '/api/orders/$id';
  static String orderStatusEndpoint(String id) => '/api/orders/$id/status';

  // Authenticated ping (token validity)
  static const String pingEndpoint = '/api/ping';

  // Full URLs
  static String get registerUrl => '$baseUrl$registerEndpoint';
  static String get verifyEmailUrl => '$baseUrl$verifyEmailEndpoint';
  static String get resendVerificationUrl =>
      '$baseUrl$resendVerificationEndpoint';
  static String get loginUrl => '$baseUrl$loginEndpoint';
  static String get forgotPasswordUrl => '$baseUrl$forgotPasswordEndpoint';
  static String get resetPasswordUrl => '$baseUrl$resetPasswordEndpoint';
  static String get updateProfileUrl => '$baseUrl$updateProfileEndpoint';
  static String get goodsUrl => '$baseUrl$goodsEndpoint';
  static String get ordersUrl => '$baseUrl$ordersEndpoint';
  static String get pingUrl => '$baseUrl$pingEndpoint';

  // Timeout durations
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
