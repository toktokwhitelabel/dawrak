import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/soft_card.dart';
import '../../data/models/queue_ticket.dart';
import '../../domain/queue_engine.dart';

/// قايمة الدور: اللي جوه دلوقتي، وبعده اللي مستنيين بالترتيب.
class QueueListCard extends StatelessWidget {
  const QueueListCard({
    super.key,
    required this.tickets,
    this.highlightTicketId,
    this.emptyLabel = 'مفيش حد مستني، تقدر تاخد دورك على طول.',
  });

  final List<QueueTicket> tickets;
  final String? highlightTicketId;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (tickets.isEmpty) {
      return SoftCard(
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, color: AppColors.success),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                emptyLabel,
                style: const TextStyle(fontSize: 13.5, color: AppColors.inkSoft),
              ),
            ),
          ],
        ),
      );
    }

    final serving = QueueEngine.servingTicket(tickets);
    final waiting = QueueEngine.waitingTickets(tickets);

    return SoftCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          if (serving != null)
            _QueueTile(
              name: serving.customerName,
              label: 'داخل دلوقتي',
              isServing: true,
              isMe: serving.id == highlightTicketId,
            ),
          for (var index = 0; index < waiting.length; index++)
            _QueueTile(
              name: waiting[index].customerName,
              label: waiting[index].isWalkIn ? 'جاي من غير حجز' : 'مستني',
              position: index + 1,
              isMe: waiting[index].id == highlightTicketId,
            ),
        ],
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({
    required this.name,
    required this.label,
    this.position,
    this.isServing = false,
    this.isMe = false,
  });

  final String name;
  final String label;
  final int? position;
  final bool isServing;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: isMe ? AppColors.primarySoft.withValues(alpha: 0.45) : null,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isServing ? AppColors.primary : AppColors.background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: isServing
                ? const Icon(
                    Icons.content_cut_rounded,
                    size: 16,
                    color: Colors.white,
                  )
                : Text(
                    Formatters.digits(position),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkSoft,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isMe ? 'أنت' : Formatters.shortName(name),
              style: TextStyle(
                fontSize: 14,
                fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
                color: isMe ? AppColors.primaryDark : AppColors.ink,
              ),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isServing ? AppColors.primary : AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
