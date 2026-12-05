# دورك (Dawrak)

تطبيق حجز دور في صالونات الحلاقة — Flutter + Firebase، عربي بالكامل وواجهة RTL.

العميل يشوف الصالونات القريبة منه، عدد اللي في الدور، والوقت المتوقع، ويحجز بضغطة.
الحلاق بيمشي الدور من جوه نفس التطبيق، والإدارة بتشوف حجوزات اليوم والإيراد.

## المميزات

- تسجيل دخول برقم الموبايل وكود تحقق (Firebase Auth / OTP).
- قائمة صالونات بالمنطقة مع بحث وفلتر، عدد اللي في الدور والانتظار المتوقع.
- حجز بضغطة واحدة، وشاشة دور بتتحدّث لحظيًا (مكانك، الوقت الباقي، اللي قدامك).
- إشعار FCM لما الدور يقرب (فاضل زبونين).
- لوحة الحلاق: الزبون اللي على الكرسي، زرار "التالي"، زبون من غير حجز، وإيقاف الحجز مؤقتًا.
- لوحة إدارة: حجوزات اليوم، الإيراد، متوسط الانتظار، رسم للحجوزات على مدار اليوم، وآخر الحجوزات.
- إلغاء الحجز من العميل، وإلغاء تلقائي لو مشي عن دوره (منطق الدور في `QueueEngine`).

## التشغيل

```bash
flutter pub get

# وضع العرض: بيانات محلية جاهزة، من غير أي إعداد Firebase
flutter run -d chrome

# فيديو الديمو (سيناريو تلقائي)
flutter build web --release --dart-define=AUTOPLAY=true

# مع Firebase حقيقي
dart pub global activate flutterfire_cli
flutterfire configure          # يكتب lib/core/config/firebase_options.dart
flutter run --dart-define=FIREBASE=true
```

وضع العرض بيشتغل أوتوماتيك لو Firebase مش متظبط، عشان التطبيق يفتح من غير أي مفاتيح.

## هيكل المشروع

```
lib/
  core/        الثيم، الألوان، الأدوات المساعدة، والودجات المشتركة
  data/
    models/        Salon, QueueTicket, AppUser, DayStats
    repositories/  عقود البيانات (SalonRepository, TicketRepository)
    demo/          تنفيذ محلي في الذاكرة + بيانات جاهزة (وضع العرض)
    firebase/      تنفيذ Firestore و Auth و FCM
    services/      AuthService, NotificationService
  domain/      منطق الدور والأرقام (نقي ومختبر)
  state/       Riverpod providers و AuthController
  features/    الشاشات: auth, salons, salon, ticket, barber, admin, profile
  demo/        سيناريو العرض التلقائي (للفيديو بس)
```

## الاختبارات

```bash
flutter test
```

١٥ اختبار على منطق الدور، حساب أرقام اليوم، ومستودع البيانات المحلي.

## ملاحظات

- فيديو الديمو مسجّل بـ `--dart-define=AUTOPLAY=true`: سيناريو في `lib/demo/demo_driver.dart`
  بيدوس على الأزرار بترتيب ثابت. الكود ده مش شغال في النسخة العادية.
- الإشعارات في وضع العرض محاكاة داخل التطبيق؛ الإشعار الحقيقي عن طريق FCM topic لكل صالون
  (`salon_<id>`)، ومحتاج Cloud Function أو لوحة حلاق تبعت الرسالة.
- قواعد Firestore المقترحة في `firestore.rules`.
