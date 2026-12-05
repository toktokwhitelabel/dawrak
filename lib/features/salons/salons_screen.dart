import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/fade_slide_in.dart';
import '../../data/models/salon.dart';
import '../../demo/demo_driver.dart';
import '../../state/providers.dart';
import '../salon/salon_detail_screen.dart';
import 'widgets/salon_card.dart';

class SalonsScreen extends ConsumerStatefulWidget {
  const SalonsScreen({super.key});

  @override
  ConsumerState<SalonsScreen> createState() => _SalonsScreenState();
}

class _SalonsScreenState extends ConsumerState<SalonsScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    DemoDriver.instance.bindAll({'home.openSalon': _openFirstSalon});
  }

  @override
  void dispose() {
    DemoDriver.instance.unbindAll(['home.openSalon']);
    _search.dispose();
    super.dispose();
  }

  void _openFirstSalon() {
    final salons = ref.read(salonsProvider).value;
    if (salons == null || salons.isEmpty) return;
    _openSalon(salons.first);
  }

  void _openSalon(Salon salon) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SalonDetailScreen(salonId: salon.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final areaFilter = ref.watch(areaFilterProvider);

    return SafeArea(
      child: AsyncSection<List<Salon>>(
        value: ref.watch(salonsProvider),
        loadingHeight: 400,
        builder: (salons) {
          final areas = <String>{for (final salon in salons) salon.area}.toList();
          final visible = salons.where((salon) {
            final matchesArea =
                areaFilter == null || salon.area == areaFilter;
            final matchesQuery = _query.isEmpty ||
                salon.name.contains(_query) ||
                salon.area.contains(_query);
            return matchesArea && matchesQuery;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _Greeting(name: user?.name ?? ''),
              const SizedBox(height: 20),
              TextField(
                controller: _search,
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: const InputDecoration(
                  hintText: 'دوّر على صالون أو منطقة',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _AreaChip(
                      label: 'الكل',
                      selected: areaFilter == null,
                      onTap: () =>
                          ref.read(areaFilterProvider.notifier).state = null,
                    ),
                    for (final area in areas)
                      _AreaChip(
                        label: area,
                        selected: areaFilter == area,
                        onTap: () =>
                            ref.read(areaFilterProvider.notifier).state = area,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'صالونات قريبة منك',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${Formatters.digits(visible.length)} صالون',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (visible.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: EmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'مفيش صالون بالاسم ده',
                    subtitle: 'جرّب تدور باسم تاني أو تختار منطقة تانية.',
                  ),
                )
              else
                for (var index = 0; index < visible.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 60 * index),
                      child: SalonCard(
                        salon: visible[index],
                        onTap: () => _openSalon(visible[index]),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أهلاً ${name.split(' ').first}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'شوف الدور قبل ما تنزل، ومتستناش في الصالون.',
                style: TextStyle(fontSize: 13.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AppAvatar(name: name.isEmpty ? 'دورك' : name, size: 46),
      ],
    );
  }
}

class _AreaChip extends StatelessWidget {
  const _AreaChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.inkSoft,
            ),
          ),
        ),
      ),
    );
  }
}
