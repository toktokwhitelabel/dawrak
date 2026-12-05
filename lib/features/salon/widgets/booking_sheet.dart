import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/models/salon.dart';
import '../../../demo/demo_driver.dart';

/// شيت تأكيد الحجز. بيرجع true لو العميل أكّد.
Future<bool?> showBookingSheet(BuildContext context, {required Salon salon}) {
  final position = salon.waitingCount + 1;
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _BookingSheet(salon: salon, position: position),
  );
}

class _BookingSheet extends StatefulWidget {
  const _BookingSheet({required this.salon, required this.position});

  final Salon salon;
  final int position;

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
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
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final salon = widget.salon;
    final eta = widget.position <= 1
        ? 0
        : (widget.position - 1) * salon.avgServiceMinutes;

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
          const SizedBox(height: 20),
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
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'هنبعتلك إشعار قبل دورك بزبونين. لو مشيت عن دورك، الحجز بيتلغي.',
                    style: TextStyle(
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
            label: 'تأكيد الحجز',
            icon: Icons.check_rounded,
            onPressed: _confirm,
          ),
        ],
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
