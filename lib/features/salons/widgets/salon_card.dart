import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/salon.dart';
import '../../../domain/queue_engine.dart';

class SalonCard extends StatelessWidget {
  const SalonCard({super.key, required this.salon, required this.onTap});

  final Salon salon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final eta = QueueEngine.etaMinutes(
      position: salon.waitingCount + 1,
      avgServiceMinutes: salon.avgServiceMinutes,
    );

    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              AppAvatar(
                name: salon.name,
                size: 52,
                icon: Icons.content_cut_rounded,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      salon.name,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          salon.area,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          Formatters.digits(salon.rating),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _SalonStatus(salon: salon),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              _Fact(
                label: 'في الدور',
                value: salon.waitingCount == 0
                    ? 'فاضي'
                    : '${Formatters.digits(salon.waitingCount)} أشخاص',
              ),
              const _FactDivider(),
              _Fact(label: 'الانتظار', value: Formatters.wait(eta)),
              const _FactDivider(),
              _Fact(label: 'الحلقة', value: Formatters.money(salon.priceEgp)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SalonStatus extends StatelessWidget {
  const _SalonStatus({required this.salon});

  final Salon salon;

  @override
  Widget build(BuildContext context) {
    if (salon.bookingPaused) {
      return const StatusChip(
        label: 'الحجز متوقف',
        color: AppColors.danger,
        background: AppColors.dangerSoft,
        icon: Icons.pause_circle_outline,
      );
    }
    if (salon.waitingCount == 0) {
      return const StatusChip(
        label: 'فاضي',
        color: AppColors.success,
        background: AppColors.successSoft,
        icon: Icons.bolt_rounded,
      );
    }
    return StatusChip(
      label: salon.isBusy ? 'زحمة' : 'متاح',
      color: salon.isBusy ? AppColors.danger : AppColors.primary,
      background: salon.isBusy ? AppColors.dangerSoft : AppColors.primarySoft,
      icon: Icons.groups_rounded,
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _FactDivider extends StatelessWidget {
  const _FactDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: AppColors.line,
    );
  }
}
