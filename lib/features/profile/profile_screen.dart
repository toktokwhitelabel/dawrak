import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/soft_card.dart';
import '../../data/models/app_user.dart';
import '../../state/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final config = ref.watch(appConfigProvider);

    if (user == null) return const SizedBox.shrink();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const Text(
            'حسابي',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 16),
          SoftCard(
            child: Row(
              children: [
                AppAvatar(name: user.name, size: 58),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        Formatters.digits(user.phone),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.role.label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (config.demoMode) ...[
            const SizedBox(height: 22),
            const Text(
              'شوف التطبيق من ناحية تانية',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'بدّل بين حساب العميل والحلاق والإدارة (متاح في وضع العرض).',
              style: TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            _RoleSwitcher(current: user.role),
          ],
          const SizedBox(height: 22),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _Tile(
                  icon: Icons.notifications_none_rounded,
                  label: 'إشعارات الدور',
                  trailing: Switch(value: true, onChanged: (_) {}),
                ),
                const Divider(indent: 16, endIndent: 16),
                _Tile(
                  icon: Icons.translate_rounded,
                  label: 'اللغة',
                  trailing: const Text(
                    'العربية',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                _Tile(
                  icon: Icons.info_outline_rounded,
                  label: 'عن التطبيق',
                  trailing: const Text(
                    '١.٠.٠',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('تسجيل الخروج'),
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
          ),
        ],
      ),
    );
  }
}

class _RoleSwitcher extends ConsumerWidget {
  const _RoleSwitcher({required this.current});

  final AppUserRole current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SegmentedButton<AppUserRole>(
      segments: const [
        ButtonSegment(
          value: AppUserRole.customer,
          label: Text('عميل'),
          icon: Icon(Icons.person_outline_rounded, size: 18),
        ),
        ButtonSegment(
          value: AppUserRole.barber,
          label: Text('حلاق'),
          icon: Icon(Icons.content_cut_rounded, size: 18),
        ),
        ButtonSegment(
          value: AppUserRole.admin,
          label: Text('إدارة'),
          icon: Icon(Icons.insights_rounded, size: 18),
        ),
      ],
      selected: {current},
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.surface,
        selectedBackgroundColor: AppColors.primary,
        selectedForegroundColor: Colors.white,
        foregroundColor: AppColors.inkSoft,
        side: const BorderSide(color: AppColors.line),
      ),
      onSelectionChanged: (selection) {
        ref.read(authControllerProvider.notifier).switchRole(selection.first);
        ref.read(homeTabProvider.notifier).state = 0;
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, this.trailing});

  final IconData icon;
  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20, color: AppColors.inkSoft),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      trailing: trailing,
      dense: true,
    );
  }
}
