// lib/config.dart

class AppConfig {
  static const String baseUrl = "http://localhost:8000/wellness_api";
  // If running on device or emulator, you may need a LAN IP instead of localhost:
  // static const String baseUrl = "htstp://10.8.23.121:8000/wellness_api";

  static const String stripePublishableKey =
      "pk_test_51S2QEb0wj2dRInXHBTO327BQedytzt6JLmXkQtOo6wVJC1TwqJUsoqgCFlQf38QMNeJ7m9qpogDcuILVAC5rQXPs00MR9Zt2X2";
}
