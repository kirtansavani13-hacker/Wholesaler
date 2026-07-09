import 'package:intl/intl.dart';

class FormatUtil {
  /// Formats a double price into Indian Rupees (INR) format (e.g. ₹1,200.00 or ₹1,200).
  static String formatPrice(double price) {
    final format = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: price % 1 == 0 ? 0 : 2,
    );
    return format.format(price);
  }

  /// Formats double distance in km to 1 decimal place (e.g. "1.2 km" or "0.4 km").
  static String formatDistance(double km) {
    if (km < 0.1) {
      return "${(km * 1000).toStringAsFixed(0)} m";
    }
    return "${km.toStringAsFixed(1)} km";
  }
}
