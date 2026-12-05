import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/queue_ticket.dart';
import '../../domain/queue_engine.dart';
import '../../state/providers.dart';
import '../ticket/my_ticket_screen.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const SizedBox.shrink();

    final active = ref.watch(myTicketsProvider(user.id));
    final history = ref.watch(myHistoryProvider(user.id));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
        children: [
          const Text(
            'حجزي',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'الأدوار اللي إنت فيها دلوقتي، واللي حجزتها قبل كده.',
            style: TextStyle(fontSize: 13.5, color: AppColors.muted),
          ),
          const SizedBox(height: 18),
          AsyncSection<List<QueueTicket>>(
            value: active,
            loadingHeight: 220,
            builder: (tickets) {
              if (tickets.isEmpty) {
                return const EmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'مفيش حجز شغال',
                  subtitle: 'اختار صالون من تاب الصالونات واحجز دورك بضغطة.',
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < tickets.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _BookingCard(ticket: tickets[i]),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 28),
          const SectionHeader(title: 'حجوزات فاتت'),
          const SizedBox(height: 10),
          AsyncSection<List<QueueTicket>>(
            value: history,
            loadingHeight: 150,
            builder: (tickets) {
              if (tickets.isEmpty) {
                return const EmptyState(
                  icon: Icons.history_rounded,
                  title: 'لسه مفيش حجوزات قديمة',
                  subtitle: 'كل حجز يخلص أو يتلغي هيظهر هنا بمعاده.',
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < tickets.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _HistoryCard(ticket: tickets[i]),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// كارت حجز قديم: خلص أو اتلغى.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.ticket});

  final QueueTicket ticket;

  @override
  Widget build(BuildContext context) {
    final done = ticket.status == TicketStatus.done;
    final when = ticket.scheduledAt ?? ticket.createdAt;

    return SoftCard(
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: done ? AppColors.successSoft : AppColors.background,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              done ? Icons.check_rounded : Icons.close_rounded,
              size: 20,
              color: done ? AppColors.success : AppColors.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.salonName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${Formatters.day(when)} · ${Formatters.clock(when)}',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          StatusChip(
            label: done ? 'خلص' : 'اتلغى',
            color: done ? AppColors.success : AppColors.muted,
            background: done ? AppColors.successSoft : AppColors.background,
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.ticket});

  final QueueTicket ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(salonByIdProvider(ticket.salonId));
    final queue = ref.watch(salonQueueProvider(ticket.salonId)).value ??
        const <QueueTicket>[];
    final position = ticket.status == TicketStatus.serving
        ? 0
        : QueueEngine.positionOf(queue, ticket.id);
    final eta = QueueEngine.etaMinutes(
      position: position,
      avgServiceMinutes: salon?.avgServiceMinutes ?? 20,
    );

    return SoftCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MyTicketScreen(salonId: ticket.salonId),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.salonName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              StatusChip(
                label: position == 0 ? 'دورك الآن' : 'في الدور',
                color: position == 0 ? AppColors.success : AppColors.primary,
                background: position == 0
                    ? AppColors.successSoft
                    : AppColors.primarySoft,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MiniFact(
                label: 'رقم الدور',
                value: Formatters.digits(ticket.number),
              ),
              const SizedBox(width: 26),
              _MiniFact(
                label: 'مكانك',
                value: position == 0 ? 'داخل' : Formatters.digits(position),
              ),
              const SizedBox(width: 26),
              _MiniFact(
                label: 'الانتظار',
                value: position == 0 ? '—' : Formatters.wait(eta),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniFact extends StatelessWidget {
  const _MiniFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
