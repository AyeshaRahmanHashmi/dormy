import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String date(DateTime d, {String? locale}) =>
      DateFormat.yMMMd(locale).format(d);

  static String dateTime(DateTime d, {String? locale}) =>
      DateFormat.yMMMd(locale).add_jm().format(d);

  static String pkr(num amount) =>
      'Rs ${NumberFormat.decimalPattern().format(amount)}';

  static String priceRange(int? min, int? max) {
    if (min == null && max == null) return '—';
    if (min != null && max != null && min != max) {
      return '${pkr(min)} – ${pkr(max)}';
    }
    return pkr((min ?? max)!);
  }
}
