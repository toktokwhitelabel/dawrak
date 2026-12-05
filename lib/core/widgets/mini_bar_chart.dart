import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// رسم بسيط لعدد الحجوزات على مدار اليوم.
class MiniBarChart extends StatelessWidget {
  const MiniBarChart({
    super.key,
    required this.data,
    this.firstHour = 10,
    this.lastHour = 22,
    this.height = 132,
  });

  final Map<int, int> data;
  final int firstHour;
  final int lastHour;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hours = [for (var hour = firstHour; hour <= lastHour; hour++) hour];
    final maxValue = data.values.isEmpty
        ? 1
        : data.values.reduce((a, b) => a > b ? a : b).clamp(1, 100);
    final currentHour = DateTime.now().hour;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, animation, _) {
        return Column(
          children: [
            SizedBox(
              height: height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final hour in hours)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: (height - 22) *
                                  ((data[hour] ?? 0) / maxValue) *
                                  animation,
                              decoration: BoxDecoration(
                                color: hour == currentHour
                                    ? AppColors.primary
                                    : AppColors.primarySoft,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              Formatters.digits(hour),
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
