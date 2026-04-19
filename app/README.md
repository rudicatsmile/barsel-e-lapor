# Flutter E-Bayar Mobile Application

A cross-platform mobile application built with Flutter and GetX state management for the E-Bayar system.

## Features

- **Authentication System**: Secure login with JWT token-based authentication
- **Responsive Dashboard**: Clean and intuitive dashboard with navigation menu
- **State Management**: Using GetX for reactive programming and efficient state management
- **Clean Architecture**: Well-structured codebase with separation of concerns

## Architecture

The application follows clean architecture principles with the following structure:

```
lib/
├── core/
│   ├── constants/          # App constants and configurations
│   ├── network/            # Network utilities and API clients
│   ├── routes/             # Route definitions
│   └── utils/              # Utility functions
├── data/
│   ├── models/             # Data models and entities
│   ├── providers/          # API providers and data sources
│   └── repositories/       # Repository implementations
├── domain/
│   ├── entities/           # Domain entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/          # Business logic use cases
├── presentation/
│   ├── controllers/        # GetX controllers
│   ├── pages/             # UI pages/screens
│   └── widgets/           # Reusable widgets
└── main.dart              # Application entry point
```

## Prerequisites

- Flutter SDK (>= 2.0.0)
- Dart SDK (>= 2.12.0)
- Android Studio / Xcode / VS Code
- PHP Backend API (already implemented in `/mobile/backend/`)

## Installation

1. **Clone the repository**:

   ```bash
   git clone https://github.com/rudicatsmile/kapuas_ebayar.git
   cd kapuas_ebayar/mobile/app
   ```

2. **Install dependencies**:

   ```bash
   flutter pub get
   ```

3. **Configure API endpoint**:
   Edit `lib/core/constants/app_constants.dart` to set your backend API URL:

   ```dart
   static const String baseUrl = 'http://your-server/mobile/backend/api';
   ```

4. **Run the application**:
   ```bash
   flutter run
   ```

## Dependencies

- **get**: ^4.6.5 - State management
- **http**: ^0.13.5 - HTTP client
- **shared_preferences**: ^2.2.2 - Local storage
- **flutter_secure_storage**: ^8.1.0 - Secure storage for tokens
- **flutter_svg**: ^2.0.7 - SVG support
- **cached_network_image**: ^3.3.0 - Network image caching

## Configuration

### API Configuration

Update the base URL in `lib/core/constants/app_constants.dart`:

```dart
class AppConstants {
  static const String baseUrl = 'http://localhost/mobile/backend/api';
  static const String loginEndpoint = '/login.php';
  static const String profileEndpoint = '/profile.php';
}
```

### Authentication

The app uses JWT token-based authentication with automatic token refresh and secure storage.

## Usage

### Authentication Flow

1. User enters username and password
2. App validates input and sends to backend API
3. Backend returns `access_token` + `refresh_token`
4. App stores `access_token` and `refresh_token` in secure storage
5. `access_token` is included in all subsequent API requests

### Token Refresh (Auto)

- **Durasi token (backend)**:
  - Access token: `JWT_ACCESS_EXPIRATION` (default 3600 detik / 1 jam)
  - Refresh token: `JWT_REFRESH_EXPIRATION` (default 30 hari), dibatasi 7 hari jika `remember_me=false`
- **Endpoint refresh**: `POST /refresh_token.php` dengan body JSON `{ "refresh_token": "..." }`
- **Mekanisme di mobile**:
  - Interceptor request selalu menambahkan `Authorization: Bearer <access_token>` jika tersedia
  - Jika respons `401 Unauthorized` diterima, interceptor memanggil `/refresh_token.php` memakai `refresh_token`
  - Setelah refresh berhasil, request yang gagal akan di-retry otomatis 1 kali dengan token baru
  - Jika refresh token invalid/kedaluwarsa, token dihapus dan user diarahkan ke halaman login
  - Backoff strategy dipakai untuk membatasi retry refresh berlebihan saat refresh gagal berulang

### State Management

The app uses GetX for state management:

- Controllers handle business logic
- Reactive variables for UI updates
- Dependency injection for services

## Development

### Adding New Features

1. Create models in `lib/data/models/`
2. Add API methods in `lib/data/providers/`
3. Implement repository in `lib/data/repositories/`
4. Create controller in `lib/presentation/controllers/`
5. Build UI in `lib/presentation/pages/`
6. Add routes in `lib/core/routes/app_routes.dart`

### Testing

Run tests with:

```bash
flutter test
```

## Realisasi Belanja (Popup Detail)

Popup detail pada menu **Realisasi Belanja** memuat data secara async dari backend dan menampilkan nilai **Pagu**, **Realisasi**, dan **% Realisasi** dalam satu baris horizontal (tanpa scrolling horizontal). Kolom **Kode Rekening** menampilkan `nmrekening` dari tabel `ta_rekngaji` dengan menyimpan nilai `kdrekening` sebagai value.

Komponen terkait:

- Endpoint detail backend: `/get_belanja_detail.php` (menggabungkan `ta_apbd`, `ta_payment_upload`, `ta_payment_upload_belanja`, dan `ta_rekngaji`)
- UI popup: `lib/presentation/pages/administrator/realisasi_belanja_page.dart`
- Controller: `lib/presentation/controllers/realisasi_belanja_controller.dart`
- Model detail: `lib/data/models/realisasi_apbd_detail_model.dart`

## Building for Production

### Android

```bash
flutter build apk --release
```

### iOS

```bash
flutter build ios --release
```

## Troubleshooting

### Common Issues

1. **API Connection Failed**: Check your backend API URL and CORS settings
2. **Token Storage Issues**: Ensure `flutter_secure_storage` is properly configured
3. **Build Errors**: Run `flutter clean` and `flutter pub get`

### Debug Mode

Enable debug mode in `lib/main.dart`:

```dart
void main() {
  runApp(MyApp());
  Get.config(enableLog: true);
}
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please open an issue on the GitHub repository.
