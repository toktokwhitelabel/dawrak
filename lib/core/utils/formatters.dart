/// أدوات تنسيق بسيطة: أرقام عربية، أسعار، أوقات.
class Formatters {
  const Formatters._();

  static const List<String> _arabicDigits = [
    '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
  ];

  /// بيحوّل أي أرقام إنجليزية في النص لأرقام عربية.
  static String digits(Object? value) {
    if (value == null) return '';
    final buffer = StringBuffer();
    for (final rune in value.toString().runes) {
      final char = String.fromCharCode(rune);
      final index = int.tryParse(char);
      buffer.write(index == null ? char : _arabicDigits[index]);
    }
    return buffer.toString();
  }

  static String money(int egp) => '${digits(egp)} ج.م';

  static String minutes(int value) {
    if (value <= 0) return 'دلوقتي';
    if (value < 60) return '${digits(value)} دقيقة';
    final hours = value ~/ 60;
    final rest = value % 60;
    if (rest == 0) return '${digits(hours)} ساعة';
    return '${digits(hours)} ساعة و${digits(rest)} دقيقة';
  }

  /// صيغة قصيرة للانتظار تناسب الكروت: "~٧٢ دقيقة".
  static String wait(int minutes) =>
      minutes <= 0 ? 'مفيش انتظار' : '~${digits(minutes)} دقيقة';

  static String clock(DateTime time) {
    final hour24 = time.hour;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final period = hour24 < 12 ? 'ص' : 'م';
    final minute = time.minute.toString().padLeft(2, '0');
    return '${digits(hour12)}:${digits(minute)} $period';
  }

  static const List<String> _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  /// يوم الشهر والشهر: "٥ ديسمبر".
  static String day(DateTime date) =>
      '${digits(date.day)} ${_months[date.month - 1]}';

  /// اسم مختصر: "أحمد محمد" → "أحمد م."
  static String shortName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first;
    return '${parts.first} ${parts[1].substring(0, 1)}.';
  }

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '؟';
    if (parts.length == 1) return parts.first.substring(0, 1);
    return '${parts.first.substring(0, 1)} ${parts.elementAt(1).substring(0, 1)}';
  }
}
