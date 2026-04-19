class AppConstants {
  // App Info
  static const String appName = 'E-Lapor Barsel';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'https://halibar.co.id/perbend/api-elapor/api';
  //    "https://ebayar.smkdp1.my.id/KAPUAS/e-bayar2/mobile/backend/api";

  static const String loginEndpoint = '/login.php';
  static const String profileEndpoint = '/profile.php';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String rememberMeKey = 'remember_me';

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration splashDuration = Duration(seconds: 2);

  // Validation
  static const int minPasswordLength = 6;
  static const int maxUsernameLength = 50;

  // Error Messages
  static const String networkError = 'Koneksi internet tidak tersedia';
  static const String serverError = 'Terjadi kesalahan pada server';
  static const String unknownError = 'Terjadi kesalahan yang tidak diketahui';
  static const String invalidCredentials = 'Username atau password salah';
  static const String sessionExpired = 'Sesi anda telah berakhir';

  // Success Messages
  static const String loginSuccess = 'Login berhasil';
  static const String logoutSuccess = 'Logout berhasil';

  // Menu Items
  static const List<Map<String, dynamic>> dashboardMenus = [
    {
      'title': 'SP2D',
      'icon': 'assets/icons/sp2d.svg',
      'route': '/sp2d',
      'color': '#FF6B6B',
    },
    {
      'title': 'SPM',
      'icon': 'assets/icons/spm.svg',
      'route': '/spm',
      'color': '#4ECDC4',
    },
    {
      'title': 'SPJ',
      'icon': 'assets/icons/spj.svg',
      'route': '/spj',
      'color': '#45B7D1',
    },
    {
      'title': 'PAJAK',
      'icon': 'assets/icons/pajak.svg',
      'route': '/pajak',
      'color': '#96CEB4',
    },
    {
      'title': 'REPORT',
      'icon': 'assets/icons/report.svg',
      'route': '/report',
      'color': '#FFEAA7',
    },
    {
      'title': 'SETTING',
      'icon': 'assets/icons/setting.svg',
      'route': '/setting',
      'color': '#DDA0DD',
    },
  ];
}
