import 'package:intl/intl.dart';

final NumberFormat pesoFormat = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);

String formatPeso(num amount) => pesoFormat.format(amount);