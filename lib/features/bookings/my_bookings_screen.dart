import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/empty_state.dart';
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

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text(
              'حجزي',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'كل الأدوار اللي إنت فيها دلوقتي.',
              style: TextStyle(fontSize: 13.5, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: user == null
                ? const SizedBox.shrink()
                : AsyncSection<List<QueueTicket>>(
                    value: ref.watch(myTicketsProvider(user.id)),
                    loadingHeight: 300,
                    builder: (tickets) {
                      if (tickets.isEmpty) {
                        return const EmptyState(
                          icon: Icons.event_available_outlined,
                          title: 'مفيش حجز شغال',
                          subtitle:
                              'اختار صالون من تاب الصالونات واحجز دورك بضغطة.',
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: tickets.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _BookingCard(ticket: tickets[index]),
                      );
                    },
                  ),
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
