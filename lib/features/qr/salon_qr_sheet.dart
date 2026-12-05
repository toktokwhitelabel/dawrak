import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/models/salon.dart';

/// رابط الصالون اللي بيتحط في الكود. بيتبدل من غير كود:
/// `--dart-define=WEB_BASE_URL=https://example.com`
const String _webBaseUrl = String.fromEnvironment(
  'WEB_BASE_URL',
  defaultValue: 'https://toktokwhitelabel.github.io/dawrak',
);

String salonWebLink(Salon salon) => '$_webBaseUrl/?salon=${salon.id}';

/// كود QR بيتطبع على باب الصالون: الزبون يصوره ويحجز من غير ما ينزّل التطبيق.
Future<void> showSalonQrSheet(BuildContext context, {required Salon salon}) {
  final link = salonWebLink(salon);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'كود الحجز على الباب',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'الزبون يصور الكود بكاميرا الموبايل ويحجز دوره من غير ما ينزّل التطبيق.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: QrImageView(
              data: link,
              size: 210,
              backgroundColor: Colors.white,
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            salon.name,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            link,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'انسخ الرابط',
            icon: Icons.copy_rounded,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: link));
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    ),
  );
}
