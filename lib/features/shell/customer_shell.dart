import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/deep_link.dart';
import '../../core/theme/app_colors.dart';
import '../../state/providers.dart';
import '../bookings/my_bookings_screen.dart';
import '../profile/profile_screen.dart';
import '../salon/salon_detail_screen.dart';
import '../salons/salons_screen.dart';

/// شاشة العميل: الصالونات، حجزي، حسابي.
class CustomerShell extends ConsumerStatefulWidget {
  const CustomerShell({super.key});

  @override
  ConsumerState<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends ConsumerState<CustomerShell> {
  /// عشان الرابط يفتح الصالون مرة واحدة بس، مش كل ما الشاشة تتبني.
  static String? _openedSalonId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openDeepLink());
  }

  /// لو الرابط فيه `?salon=` (كود الـQR على باب الصالون) نفتح الصالون على طول.
  Future<void> _openDeepLink() async {
    final salonId = deepLinkSalonId();
    if (salonId == null || salonId == _openedSalonId || !mounted) return;
    _openedSalonId = salonId;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SalonDetailScreen(salonId: salonId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(homeTabProvider);

    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: const [
          SalonsScreen(),
          MyBookingsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (index) =>
            ref.read(homeTabProvider.notifier).state = index,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'الصالونات',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number_rounded),
            label: 'حجزي',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
      backgroundColor: AppColors.background,
    );
  }
}
