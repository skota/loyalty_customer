# LoyaltyCustomer

Customer app for the book "Practical Flutter and Phoenix" book.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


## Runtime configuration

The scaffold reads API settings from `--dart-define` values:

```bash
flutter run \
  --dart-define=SERVER_URL=http://localhost:4000 \
  --dart-define=API_BEARER_TOKEN=secret123
```

If those values are not provided, the app falls back to local defaults in
`lib/config/app_config.dart`.
