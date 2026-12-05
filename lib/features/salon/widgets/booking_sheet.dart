import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/models/salon.dart';
import '../../../demo/demo_driver.dart';

/// نتيجة شيت الحجز: ميعاد محدد، أو null لو العميل حجز "دلوقتي".
class BookingChoice {
  const BookingChoice({this.scheduledAt});

  final DateTime? scheduledAt;
}

/// شيت تأكيد الحجز. بيرجع اختيار العميل، أو null لو قفل الشيت.
Future<BookingChoice?> showBookingSheet(
  BuildContext context, {
  required Salon salon,
}) {
  final position = salon.waitingCount + 1;
  return showModalBottomSheet<BookingChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _BookingSheet(salon: salon, position: position),
  );
}

/// مواعيد الحجز المسبق: النهاردة لو لسه فيه وقت، وإلا بكرة.
class BookingDay {
  const BookingDay({required this.isTomorrow, required this.slots});

  final bool isTomorrow;
  final List<DateTime> slots;
}

BookingDay bookingDay(Salon salon, {DateTime? from}) {
  final now = from ?? DateTime.now();
  final today = _slotsFrom(salon, now);
  if (today.isNotEmpty) {
    return BookingDay(isTomorrow: false, slots: today);
  }
  final tomorrow = DateTime(now.year, now.month, now.day + 1, 9);
  return BookingDay(isTomorrow: true, slots: _slotsFrom(salon, tomorrow));
}

/// [start] هو أول وقت ممكن الحجز فيه (بيفتح من ١٠ الصبح ويقفل ١١ بالليل).
List<DateTime> _slotsFrom(Salon salon, DateTime start) {
  const openHour = 10;
  const closeHour = 23;
  final step = salon.avgServiceMinutes < 15 ? 15 : salon.avgServiceMinutes;

  var next = start.hour < openHour
      ? DateTime(start.year, start.month, start.day, openHour)
      : start.add(Duration(minutes: step));
  if (next.minute % 5 != 0) {
    next = DateTime(next.year, next.month, next.day, next.hour,
        ((next.minute + 4) ~/ 5) * 5);
  }

  final closing = DateTime(next.year, next.month, next.day, closeHour);
  final slots = <DateTime>[];
  while (slots.length < 8 && next.isBefore(closing)) {
    slots.add(next);
    next = next.add(Duration(minutes: step));
  }
  return slots;
}

class _BookingSheet extends StatefulWidget {
  const _BookingSheet({required this.salon, required this.position});

  final Salon salon;
  final int position;

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  bool _withTime = false;
  DateTime? _slot;

  @override
  void initState() {
    super.initState();
    DemoDriver.instance.bindAll({'sheet.confirm': _confirm});
  }

  @override
  void dispose() {
    DemoDriver.instance.unbindAll(['sheet.confirm']);
    super.dispose();
  }

  void _confirm() {
    if (!mounted) return;
    if (_withTime && _slot == null) return;
    Navigator.of(context)
        .pop(BookingChoice(scheduledAt: _withTime ? _slot : null));
  }

  @override
  Widget build(BuildContext context) {
    final salon = widget.salon;
    final eta = widget.position <= 1
        ? 0
        : (widget.position - 1) * salon.avgServiceMinutes;
    final day = bookingDay(salon);
    final slots = day.slots;
    final canConfirm = !_withTime || _slot != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'تأكيد الحجز',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            salon.name,
            style: const TextStyle(fontSize: 14, color: AppColors.muted),
          ),
          const SizedBox(height: 18),
          _ModeSwitch(
            withTime: _withTime,
            onChanged: (value) => setState(() => _withTime = value),
          ),
          const SizedBox(height: 16),
          if (_withTime) ...[
            if (slots.isEmpty)
              const _SlotsEmpty()
            else ...[
              Text(
                day.isTomorrow
                    ? 'مفيش مواعيد النهاردة، دي مواعيد بكرة'
                    : 'اختار ميعاد يناسبك',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final slot in slots)
                    _SlotChip(
                      label: Formatters.clock(slot),
                      selected: _slot == slot,
                      onTap: () => setState(() => _slot = slot),
                    ),
                ],
              ),
              const SizedBox(height: 6),
            ],
          ],
          const SizedBox(height: 10),
          if (_withTime)
            _SummaryRow(
              icon: Icons.event_available_rounded,
              label: 'الميعاد',
              value: _slot == null ? 'اختار ميعاد' : Formatters.clock(_slot!),
            )
          else ...[
            _SummaryRow(
              icon: Icons.confirmation_number_outlined,
              label: 'رقم دورك',
              value: Formatters.digits(widget.position),
            ),
            _SummaryRow(
              icon: Icons.schedule_rounded,
              label: 'الوقت المتوقع',
              value: eta == 0 ? 'دورك على طول' : Formatters.wait(eta),
            ),
          ],
          _SummaryRow(
            icon: Icons.payments_outlined,
            label: 'سعر الحلقة',
            value: Formatters.money(salon.priceEgp),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _withTime
                        ? 'احجز وقتك وروح في معادك. لو اتأخرت عن معادك ١٠ دقايق، الدور بيروح للي بعده.'
                        : 'هنبعتلك إشعار قبل دورك بزبونين. لو مشيت عن دورك، الحجز بيتلغي.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.primaryDark,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: _withTime ? 'احجز الميعاد' : 'تأكيد الحجز',
            icon: Icons.check_rounded,
            onPressed: canConfirm ? _confirm : null,
          ),
        ],
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.withTime, required this.onChanged});

  final bool withTime;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _ModeTab(
            label: 'دلوقتي',
            icon: Icons.flash_on_rounded,
            selected: !withTime,
            onTap: () => onChanged(false),
          ),
          _ModeTab(
            label: 'بموعد',
            icon: Icons.event_rounded,
            selected: withTime,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.primary : AppColors.muted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.ink : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _SlotsEmpty extends StatelessWidget {
  const _SlotsEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'مفيش مواعيد فاضية النهاردة، خليها دلوقتي وهنندهلك أول ما يجي دورك.',
        style: TextStyle(fontSize: 13, color: AppColors.inkSoft, height: 1.5),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: AppColors.inkSoft),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
