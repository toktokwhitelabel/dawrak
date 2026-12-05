import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/mini_bar_chart.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/app_user.dart';
import '../../data/models/day_stats.dart';
import '../../data/models/queue_ticket.dart';
import '../../data/models/salon.dart';
import '../../state/providers.dart';

/// لوحة الإدارة: أرقام اليوم، الحجوزات، وحالة الصالونات.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dayStatsProvider(null)).value ?? DayStats.empty;
    final today =
        ref.watch(todayTicketsProvider(null)).value ?? const <QueueTicket>[];
    final salons = ref.watch(salonsProvider).value ?? const <Salon>[];
    final totalWaiting =
        salons.fold<int>(0, (sum, salon) => sum + salon.waitingCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة الإدارة'),
        actions: [
          IconButton(
            tooltip: 'رجوع لواجهة العميل',
            onPressed: () => ref
                .read(authControllerProvider.notifier)
                .switchRole(AppUserRole.customer),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            children: [
              _KpiCard(
                label: 'حجوزات اليوم',
                value: Formatters.digits(stats.booked),
                hint: '${Formatters.digits(stats.cancelled)} ملغي',
                icon: Icons.confirmation_number_outlined,
              ),
              const SizedBox(width: 12),
              _KpiCard(
                label: 'إيراد اليوم',
                value: Formatters.money(stats.revenueEgp),
                hint: '${Formatters.digits(stats.completed)} حجز مكتمل',
                icon: Icons.payments_outlined,
                highlight: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _KpiCard(
                label: 'متوسط الانتظار',
                value: Formatters.minutes(stats.avgWaitMinutes),
                hint: 'من أول ما يحجز',
                icon: Icons.hourglass_empty_rounded,
              ),
              const SizedBox(width: 12),
              _KpiCard(
                label: 'مستنيين دلوقتي',
                value: Formatters.digits(totalWaiting),
                hint: 'في ${Formatters.digits(salons.length)} صالون',
                icon: Icons.groups_rounded,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'الحجوزات على مدار اليوم',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'من ١٠ الصبح لـ ١٠ بالليل',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                MiniBarChart(data: stats.hourly),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'آخر الحجوزات'),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                if (today.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'مفيش حجوزات النهاردة لسه.',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  )
                else
                  for (final ticket in today.take(5))
                    _BookingRow(ticket: ticket),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'الصالونات'),
          for (final salon in salons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SoftCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                radius: 20,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            salon.name,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            salon.area,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${Formatters.digits(salon.waitingCount)} في الدور',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(width: 10),
                    StatusChip(
                      label: salon.bookingPaused ? 'متوقف' : 'شغال',
                      color: salon.bookingPaused
                          ? AppColors.danger
                          : AppColors.success,
                      background: salon.bookingPaused
                          ? AppColors.dangerSoft
                          : AppColors.successSoft,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.hint,
    required this.icon,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String hint;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SoftCard(
        color: highlight ? AppColors.primary : AppColors.surface,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 20,
              color: highlight ? Colors.white : AppColors.primary,
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: highlight ? Colors.white : AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: highlight ? Colors.white : AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              hint,
              style: TextStyle(
                fontSize: 11,
                color: highlight ? const Color(0xCCFFFFFF) : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({required this.ticket});

  final QueueTicket ticket;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatters.shortName(ticket.customerName),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${ticket.salonName} • ${Formatters.clock(ticket.createdAt)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            Formatters.money(ticket.priceEgp),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(width: 10),
          StatusChip(
            label: ticket.status.label,
            color: _statusColor(ticket.status),
            background: _statusBackground(ticket.status),
          ),
        ],
      ),
    );
  }

  Color _statusColor(TicketStatus status) {
    switch (status) {
      case TicketStatus.done:
        return AppColors.success;
      case TicketStatus.cancelled:
        return AppColors.danger;
      case TicketStatus.serving:
        return AppColors.primary;
      case TicketStatus.waiting:
        return AppColors.inkSoft;
    }
  }

  Color _statusBackground(TicketStatus status) {
    switch (status) {
      case TicketStatus.done:
        return AppColors.successSoft;
      case TicketStatus.cancelled:
        return AppColors.dangerSoft;
      case TicketStatus.serving:
        return AppColors.primarySoft;
      case TicketStatus.waiting:
        return AppColors.background;
    }
  }
}
