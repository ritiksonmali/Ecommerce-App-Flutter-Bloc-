import 'package:intl/intl.dart';

class Formatter {
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    return formatter.format(amount);
  }

  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
  }

  static String formatOrderId(String orderId) {
    return '#${orderId.substring(0, 8).toUpperCase()}';
  }

  static String formatPhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 10) {
      return '(${phoneNumber.substring(0, 3)}) ${phoneNumber.substring(3, 6)}-${phoneNumber.substring(6)}';
    }
    return phoneNumber;
  }

  static String formatItemCount(int count) {
    if (count == 1) {
      return '$count item';
    }
    return '$count items';
  }

  static String formatRating(double rating) {
    return rating.toStringAsFixed(1);
  }

  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static String formatOrderStatus(String status) {
    return status.substring(0, 1).toUpperCase() + status.substring(1);
  }
}