import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/position_ring.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/soft_card.dart';
import '../../data/models/queue_ticket.dart';
import '../../data/services/notification_service.dart';
import '../../domain/queue_engine.dart';
import '../../state/providers.dart';
import '../common/queue_list_card.dart';

/// شاشة دور العميل: مكانه في الطابور، الوقت المتوقع، وإشعار لما يقرب.
class MyTicketScreen extends ConsumerStatefulWidget {
  const MyTicketScreen({super.key, required this.salonId});

  final String salonId;

  @override
  ConsumerState<MyTicketScreen> createState() => _MyTicketScreenState();
}

class _MyTicketScreenState extends ConsumerState<MyTicketScreen> {
  StreamSubscription<QueueAlert>? _alertsSubscription;
  Timer? _alertTimer;
  QueueAlert? _alert;
  int? _startPosition;

  @override
  void initState() {
    super.initState();
    _alertsSubscription =
        ref.read(notificationServiceProvider).alerts.listen(_onAlert);
  }

  @override
  void dispose() {
    _alertsSubscription?.cancel();
    _alertTimer?.cancel();
    super.dispose();
  }

  void _onAlert(QueueAlert alert) {
    if (!mounted) return;
    setState(() => _alert = alert);
    _alertTimer?.cancel();
    _alertTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _alert = null);
    });
  }

  Future<void> _cancel(QueueTicket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تلغي دورك؟'),
        content: const Text('لو لغيت، هتحتاج تحجز من الأول لما ترجع.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('لا'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('أيوه، الغي'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(ticketRepositoryProvider).cancel(ticketId: ticket.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final salon = ref.watch(salonByIdProvider(widget.salonId));

    if (user == null) return const SizedBox.shrink();

    final ticketAsync = ref.watch(
      myTicketProvider((salonId: widget.salonId, customerId: user.id)),
    );
    final queue = ref.watch(salonQueueProvider(widget.salonId)).value ??
        const <QueueTicket>[];
    final ticket = ticketAsync.value;

    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('دوري'),
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
        body: EmptyState(
          icon: Icons.confirmation_number_outlined,
          title: ticketAsync.isLoading ? 'بنجهّز دورك…' : 'مفيش دور حالي',
          subtitle: 'احجز دور من صفحة الصالون وهتلاقي مكانك هنا.',
          action: TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('ارجع للصالونات'),
          ),
        ),
      );
    }

    _startPosition ??= _positionOf(ticket, queue);

    return Scaffold(
      appBar: AppBar(
        title: const Text('دوري'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: _TicketBody(
        ticket: ticket,
        queue: queue,
        salonName: salon?.name ?? ticket.salonName,
        avgServiceMinutes: salon?.avgServiceMinutes ?? 20,
        alert: _alert,
        startPosition: _startPosition!,
        onCancel: () => _cancel(ticket),
      ),
    );
  }

  int _positionOf(QueueTicket ticket, List<QueueTicket> queue) {
    if (ticket.status == TicketStatus.serving) return 1;
    final position = QueueEngine.positionOf(queue, ticket.id);
    return position == 0 ? 1 : position;
  }
}

class _TicketBody extends StatelessWidget {
  const _TicketBody({
    required this.ticket,
    required this.queue,
    required this.salonName,
    required this.avgServiceMinutes,
    required this.alert,
    required this.startPosition,
    required this.onCancel,
  });

  final QueueTicket ticket;
  final List<QueueTicket> queue;
  final String salonName;
  final int avgServiceMinutes;
  final QueueAlert? alert;
  final int startPosition;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final isServing = ticket.status == TicketStatus.serving;
    final position = isServing ? 0 : QueueEngine.positionOf(queue, ticket.id);
    final eta = QueueEngine.etaMinutes(
      position: position,
      avgServiceMinutes: avgServiceMinutes,
    );
    final progress = isServing
        ? 1.0
        : (1 - ((position - 1) / (startPosition + 1))).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        _AlertBanner(alert: alert),
        const SizedBox(height: 8),
        if (ticket.isScheduled)
          _ScheduledHeader(ticket: ticket, salonName: salonName)
        else ...[
        Center(
          child: PositionRing(
            progress: progress,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isServing ? 'دورك' : 'أنت رقم',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isServing ? 'الآن' : Formatters.digits(position),
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isServing ? 'ادخل للحلاق' : Formatters.wait(eta),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Text(
            isServing
                ? 'الحلاق مستنيك دلوقتي'
                : position == 1
                    ? 'أنت التالي، اقرب من الصالون'
                    : 'فاضل ${Formatters.digits(position - 1)} أشخاص قبلك',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            salonName,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ),
        ],
        const SizedBox(height: 24),
        SoftCard(
          child: Column(
            children: [
              _DetailRow(
                label: 'رقم الدور',
                value: Formatters.digits(ticket.number),
              ),
              const Divider(height: 20),
              _DetailRow(
                label: 'نوع الحجز',
                value: ticket.isWalkIn
                    ? 'زيارة بدون حجز'
                    : ticket.isScheduled
                        ? 'حجز بموعد'
                        : 'حجز من التطبيق',
              ),
              const Divider(height: 20),
              if (ticket.isScheduled) ...[
                _DetailRow(
                  label: 'الميعاد',
                  value: Formatters.clock(ticket.scheduledAt!),
                ),
                const Divider(height: 20),
              ],
              _DetailRow(
                label: 'سعر الحلقة',
                value: Formatters.money(ticket.priceEgp),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionHeader(title: 'اللي قدامك'),
        QueueListCard(tickets: queue, highlightTicketId: ticket.id),
        const SizedBox(height: 26),
        OutlinedButton(
          onPressed: onCancel,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            side: const BorderSide(color: AppColors.dangerSoft),
          ),
          child: const Text('إلغاء الحجز'),
        ),
      ],
    );
  }
}

class _AlertBanner extends StatelessWidget {
  const _AlertBanner({required this.alert});

  final QueueAlert? alert;

  @override
  Widget build(BuildContext context) {
    final visible = alert != null;
    return AnimatedSlide(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      offset: visible ? Offset.zero : const Offset(0, -0.6),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: visible ? 1 : 0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert?.title ?? '',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      alert?.body ?? '',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xCCFFFFFF),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13.5, color: AppColors.muted),
          ),
        ),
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


/// رأس شاشة الحجز بموعد: الميعاد بدل رقم الدور.
class _ScheduledHeader extends StatelessWidget {
  const _ScheduledHeader({required this.ticket, required this.salonName});

  final QueueTicket ticket;
  final String salonName;

  @override
  Widget build(BuildContext context) {
    final at = ticket.scheduledAt!;
    final now = DateTime.now();
    final isToday =
        at.year == now.year && at.month == now.month && at.day == now.day;

    return Column(
      children: [
        const SizedBox(height: 6),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'حجز بموعد',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          Formatters.clock(at),
          style: const TextStyle(
            fontSize: 46,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isToday ? 'ميعادك النهاردة' : 'ميعادك بكرة',
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'روح الصالون في معادك، وهنبعتلك إشعار قبلها',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            salonName,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}
