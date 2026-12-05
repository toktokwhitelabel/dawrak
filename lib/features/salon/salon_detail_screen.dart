import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/queue_ticket.dart';
import '../../data/models/salon.dart';
import '../../data/repositories/ticket_repository.dart';
import '../../demo/demo_driver.dart';
import '../../domain/queue_engine.dart';
import '../../state/providers.dart';
import '../common/queue_list_card.dart';
import '../ticket/my_ticket_screen.dart';
import 'widgets/booking_sheet.dart';

class SalonDetailScreen extends ConsumerStatefulWidget {
  const SalonDetailScreen({super.key, required this.salonId});

  final String salonId;

  @override
  ConsumerState<SalonDetailScreen> createState() => _SalonDetailScreenState();
}

class _SalonDetailScreenState extends ConsumerState<SalonDetailScreen> {
  Salon? _salon;

  @override
  void initState() {
    super.initState();
    DemoDriver.instance.bindAll({'salon.book': _bookFromDemo});
  }

  @override
  void dispose() {
    DemoDriver.instance.unbindAll(['salon.book']);
    super.dispose();
  }

  void _bookFromDemo() {
    final salon = _salon;
    if (salon != null) _book(salon);
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(salonByIdProvider(widget.salonId));
    final user = ref.watch(authControllerProvider).user;
    final myTicket = user == null
        ? null
        : ref
            .watch(myTicketProvider((salonId: widget.salonId, customerId: user.id)))
            .value;

    if (salon == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _salon = salon;

    final queue = ref.watch(salonQueueProvider(widget.salonId)).value ??
        const <QueueTicket>[];
    final eta = QueueEngine.etaMinutes(
      position: salon.waitingCount + 1,
      avgServiceMinutes: salon.avgServiceMinutes,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 236,
            pinned: true,
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _CircleButton(
                icon: Icons.arrow_forward_rounded,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _SalonHero(salon: salon),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _StatsCard(salon: salon, eta: eta),
                if (myTicket != null) ...[
                  const SizedBox(height: 16),
                  _MyTicketBanner(
                    ticket: myTicket,
                    onTap: () => _openTicket(context),
                  ),
                ],
                if (salon.bookingPaused) ...[
                  const SizedBox(height: 16),
                  const _PausedBanner(),
                ],
                const SizedBox(height: 26),
                SectionHeader(
                  title: 'الدور دلوقتي',
                  trailing: Text(
                    '${Formatters.digits(queue.length)} أشخاص',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ),
                AsyncSection<List<QueueTicket>>(
                  value: ref.watch(salonQueueProvider(widget.salonId)),
                  loadingHeight: 120,
                  builder: (tickets) => QueueListCard(tickets: tickets),
                ),
                const SizedBox(height: 22),
                _BarberCard(salon: salon),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BookingBar(
        salon: salon,
        hasTicket: myTicket != null,
        onBook: () => _book(salon),
        onOpenTicket: () => _openTicket(context),
      ),
    );
  }

  void _openTicket(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MyTicketScreen(salonId: widget.salonId),
      ),
    );
  }

  Future<void> _book(Salon salon) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;

    final choice = await showBookingSheet(context, salon: salon);
    if (choice == null) return;

    try {
      await ref.read(ticketRepositoryProvider).book(
            salon: salon,
            customer: user,
            scheduledAt: choice.scheduledAt,
          );
      if (!mounted) return;
      _openTicket(context);
    } on BookingException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }
}

class _SalonHero extends StatelessWidget {
  const _SalonHero({required this.salon});

  final Salon salon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -30,
            bottom: -40,
            child: Icon(
              Icons.content_cut_rounded,
              size: 190,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 56, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  StatusChip(
                    label: salon.bookingPaused
                        ? 'الحجز متوقف مؤقتًا'
                        : (salon.waitingCount == 0 ? 'فاضي دلوقتي' : 'مفتوح'),
                    color: Colors.white,
                    background: Colors.white.withValues(alpha: 0.18),
                    icon: Icons.circle,
                  ),
                  const Spacer(),
                  Text(
                    salon.name,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 16,
                        color: Color(0xCCFFFFFF),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${salon.area} • ${salon.address}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xCCFFFFFF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${Formatters.digits(salon.rating)} (${Formatters.digits(salon.reviews)} تقييم)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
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

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.salon, required this.eta});

  final Salon salon;
  final int eta;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Row(
        children: [
          _Stat(
            label: 'في الدور',
            value: Formatters.digits(salon.waitingCount),
            icon: Icons.groups_rounded,
          ),
          const _StatDivider(),
          _Stat(
            label: 'الانتظار',
            value: Formatters.minutes(eta),
            icon: Icons.schedule_rounded,
          ),
          const _StatDivider(),
          _Stat(
            label: 'سعر الحلقة',
            value: Formatters.money(salon.priceEgp),
            icon: Icons.payments_outlined,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 34, color: AppColors.line);
  }
}

class _MyTicketBanner extends StatelessWidget {
  const _MyTicketBanner({required this.ticket, required this.onTap});

  final QueueTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: AppColors.accentSoft,
      onTap: onTap,
      child: Row(
        children: [
          const Icon(Icons.confirmation_number_rounded,
              color: AppColors.ink, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'أنت في الدور دلوقتي',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'رقم دورك ${Formatters.digits(ticket.number)} — دوس تشوف مكانك',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_left_rounded, color: AppColors.inkSoft),
        ],
      ),
    );
  }
}

class _PausedBanner extends StatelessWidget {
  const _PausedBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(Icons.pause_circle_outline, size: 20, color: AppColors.danger),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'الحلاق وقّف استقبال الحجوزات مؤقتًا، جرّب تاني بعد شوية.',
              style: TextStyle(fontSize: 13, color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarberCard extends StatelessWidget {
  const _BarberCard({required this.salon});

  final Salon salon;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Row(
        children: [
          AppAvatar(
            name: salon.barberName,
            size: 46,
            background: AppColors.accentSoft,
            foreground: AppColors.ink,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  salon.barberName,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'حلاق الصالون',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.call_outlined),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingBar extends StatelessWidget {
  const _BookingBar({
    required this.salon,
    required this.hasTicket,
    required this.onBook,
    required this.onOpenTicket,
  });

  final Salon salon;
  final bool hasTicket;
  final VoidCallback onBook;
  final VoidCallback onOpenTicket;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'الحلقة',
                  style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
                Text(
                  Formatters.money(salon.priceEgp),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 18),
            Expanded(
              child: PrimaryButton(
                label: hasTicket
                    ? 'شوف دورك'
                    : (salon.bookingPaused ? 'الحجز متوقف مؤقتًا' : 'احجز دورك'),
                icon: hasTicket
                    ? Icons.confirmation_number_rounded
                    : Icons.add_circle_outline_rounded,
                onPressed: hasTicket
                    ? onOpenTicket
                    : (salon.bookingPaused ? null : onBook),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
