/// نوع استخدام التطبيق: عميل بيحجز، حلاق بيمشي الدور، أو إدارة بتتابع الأرقام.
enum AppUserRole {
  customer('عميل'),
  barber('حلاق'),
  admin('إدارة');

  const AppUserRole(this.label);

  final String label;

  static AppUserRole fromName(String? value) {
    return AppUserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => AppUserRole.customer,
    );
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    this.role = AppUserRole.customer,
    this.salonId,
  });

  final String id;
  final String name;
  final String phone;
  final AppUserRole role;

  /// الصالون اللي بيشتغل عليه الحلاق.
  final String? salonId;

  AppUser copyWith({String? name, String? phone, AppUserRole? role, String? salonId}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      salonId: salonId ?? this.salonId,
    );
  }

  factory AppUser.fromJson(String id, Map<String, dynamic> json) {
    return AppUser(
      id: id,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      role: AppUserRole.fromName(json['role'] as String?),
      salonId: json['salonId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'role': role.name,
        'salonId': salonId,
      };
}
