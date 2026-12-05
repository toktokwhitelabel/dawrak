/// قراءة معاملات الرابط في نسخة الويب.
///
/// كود الـQR اللي على باب الصالون بيفتح:
///   https://toktokwhitelabel.github.io/dawrak/?salon=salon-anaka
/// فالتطبيق بيقرا `?salon=` ويفتح صفحة الصالون على طول.
library;

/// بيرجّع معرّف الصالون اللي في الرابط، أو null لو مفيش.
String? deepLinkSalonId() {
  final id = Uri.base.queryParameters['salon']?.trim();
  if (id == null || id.isEmpty) return null;
  return id;
}
