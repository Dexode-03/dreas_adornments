import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

final _currency = NumberFormat.currency(
  symbol: AppConstants.currencySymbol,
  decimalDigits: 0,
);

final _date = DateFormat('MMM d, yyyy');
final _dateTime = DateFormat('MMM d, yyyy - h:mm a');
final _month = DateFormat('MMM yyyy');

String formatMoney(double amount) => _currency.format(amount);

String formatDate(DateTime date) => _date.format(date);

String formatDateTime(DateTime date) => _dateTime.format(date);

String formatMonth(DateTime date) => _month.format(date);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
