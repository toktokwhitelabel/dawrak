import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/app_snack.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/app_user.dart';
import '../../data/models/day_stats.dart';
import '../../data/models/queue_ticket.dart';
import '../../demo/demo_driver.dart';
import '../../domain/queue_engine.dart';
import '../../state/providers.dart';
import '../common/queue_list_card.dart';
import '../qr/salon_qr_sheet.dart';

/// لوحة الحلاق: الزبون اللي جوه، زرار "التالي"، الزباين اللي من غير حجز،
/// ووقف الحجز مؤقتًا.
class BarberPanelScreen extends ConsumerStatefulWidget {
  const BarberPanelScreen({super.key, required this.salonId});

  final String salonId;

  @override
  ConsumerState<BarberPanelScreen> createState() => _BarberPanelScreenState();
}

class _BarberPanelScreenState extends ConsumerState<BarberPanelScreen> {
  bool _working = false;

  @override
  void initState() {
    super.initState();
    DemoDriver.instance.bindAll({
      'barber.next': _next,
      'barber.qr': _openQr,
    });
  }

  @override
  void dispose() {
    DemoDriver.instance.unbindAll(['barber.next', 'barber.qr']);
    super.dispose();
  }

  Future<void> _next() async {
    if (_working) return;
    setState(() => _working = true);
    await ref.read(ticketRepositoryProvider).callNext(salonId: widget.salonId);
    if (!mounted) return;
    setState(() => _working = false);
    showAppSnack(context, 'ناديت الزبون اللي بعده');
  }

  void _openQr() {
    final salon = ref.read(salonByIdProvider(widget.salonId));
    if (salon == null) return;
    showSalonQrSheet(context, salon: salon);
  }

  Future<void> _togglePause(bool paused) async {
    await ref.read(salonRepositoryProvider).setBookingPaused(
          salonId: widget.salonId,
          paused: paused,
        );
    if (!mounted) return;
    showAppSnack(
      context,
      paused ? 'الحجز اتوقف مؤقتًا' : 'الحجز رجع شغال',
    );
  }

  Future<void> _addWalkIn() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final salon = ref.read(salonByIdProvider(widget.salonId));

    final added = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('زبون من غير حجز'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'اسم الزبون'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: 'رقم الموبايل (اختياري)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ضيف للدور'),
          ),
        ],
      ),
    );

    if (added == true && salon != null && nameController.text.trim().isNotEmpty) {
      await ref.read(ticketRepositoryProvider).addWalkIn(
            salon: salon,
            name: nameController.text.trim(),
            phone: phoneController.text.trim(),
          );
      if (!mounted) return;
      showAppSnack(context, 'الزبون اتضاف آخر الدور');
    }

    nameController.dispose();
    phoneController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(salonByIdProvider(widget.salonId));
    final queue = ref.watch(salonQueueProvider(widget.salonId)).value ??
        const <QueueTicket>[];
    final stats = ref.watch(dayStatsProvider(widget.salonId)).value ??
        DayStats.empty;

    if (salon == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final serving = QueueEngine.servingTicket(queue, salonId: widget.salonId);
    final waiting = QueueEngine.waitingTickets(queue, salonId: widget.salonId);
    final scheduled =
        QueueEngine.scheduledTickets(queue, salonId: widget.salonId);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('لوحة الحلاق'),
            Text(
              salon.name,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'كود الحجز على الباب',
            onPressed: () => showSalonQrSheet(context, salon: salon),
            icon: const Icon(Icons.qr_code_2_rounded),
          ),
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
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          _CurrentCustomerCard(
            ticket: serving,
            onNext: _next,
            working: _working,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addWalkIn,
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                  label: const Text('زبون بدون حجز'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _togglePause(!salon.bookingPaused),
                  icon: Icon(
                    salon.bookingPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    size: 18,
                  ),
                  label: Text(
                    salon.bookingPaused ? 'تشغيل الحجز' : 'إيقاف الحجز',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: salon.bookingPaused
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _StatTile(
                label: 'خلصوا النهاردة',
                value: Formatters.digits(stats.completed),
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(width: 10),
              _StatTile(
                label: 'إيراد اليوم',
                value: Formatters.money(stats.revenueEgp),
                icon: Icons.payments_outlined,
              ),
              const SizedBox(width: 10),
              _StatTile(
                label: 'مستنيين',
                value: Formatters.digits(waiting.length),
                icon: Icons.groups_rounded,
              ),
            ],
          ),
          if (scheduled.isNotEmpty) ...[
            const SizedBox(height: 26),
            const SectionHeader(title: 'حجوزات بموعد النهاردة'),
            SoftCard(
              child: Column(
                children: [
                  for (var i = 0; i < scheduled.length; i++) ...[
                    if (i > 0) const Divider(height: 18),
                    _ScheduledTile(ticket: scheduled[i]),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 26),
          SectionHeader(
            title: 'الدور',
            trailing: salon.bookingPaused
                ? const StatusChip(
                    label: 'الحجز متوقف',
                    color: AppColors.danger,
                    background: AppColors.dangerSoft,
                  )
                : null,
          ),
          QueueListCard(
            tickets: queue,
            emptyLabel: 'مفيش حد في الدور دلوقتي.',
          ),
        ],
      ),
    );
  }
}

class _CurrentCustomerCard extends StatelessWidget {
  const _CurrentCustomerCard({
    required this.ticket,
    required this.onNext,
    required this.working,
  });

  final QueueTicket? ticket;
  final VoidCallback onNext;
  final bool working;

  @override
  Widget build(BuildContext context) {
    if (ticket == null) {
      return SoftCard(
        color: AppColors.background,
        child: Column(
          children: [
            const Icon(
              Icons.chair_outlined,
              size: 34,
              color: AppColors.muted,
            ),
            const SizedBox(height: 10),
            const Text(
              'مفيش زبون على الكرسي',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'دوس "التالي" لما حد يوصل.',
              style: TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'التالي',
              icon: Icons.skip_next_rounded,
              loading: working,
              onPressed: onNext,
            ),
          ],
        ),
      );
    }

    return SoftCard(
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(
                name: ticket!.customerName,
                size: 50,
                background: Colors.white.withValues(alpha: 0.18),
                foreground: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket!.customerName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      ticket!.isWalkIn
                          ? 'جاي من غير حجز'
                          : 'حجز رقم ${Formatters.digits(ticket!.number)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xCCFFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  Formatters.money(ticket!.priceEgp),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'التالي',
            icon: Icons.skip_next_rounded,
            loading: working,
            onPressed: onNext,
            background: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        radius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}


/// صف حجز بموعد في لوحة الحلاق.
class _ScheduledTile extends StatelessWidget {
  const _ScheduledTile({required this.ticket});

  final QueueTicket ticket;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            Formatters.clock(ticket.scheduledAt!),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            ticket.customerName,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        Text(
          ticket.customerPhone,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}
