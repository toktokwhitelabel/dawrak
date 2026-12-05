import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_snack.dart';
import '../../core/widgets/primary_button.dart';
import '../../demo/demo_driver.dart';
import '../../state/providers.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final TextEditingController _code = TextEditingController();
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    DemoDriver.instance.bindAll({'otp.fill': _fillDemoCode});
  }

  @override
  void dispose() {
    DemoDriver.instance.unbindAll(['otp.fill']);
    _code.dispose();
    super.dispose();
  }

  void _fillDemoCode() {
    _code.text = '1234';
    setState(() {});
    _verify();
  }

  Future<void> _verify() async {
    if (_code.text.length != 4 || _verifying) return;
    setState(() => _verifying = true);

    final ok = await ref
        .read(authControllerProvider.notifier)
        .verifyCode(_code.text);

    if (!mounted) return;
    setState(() => _verifying = false);

    if (ok) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    final error = ref.read(authControllerProvider).error;
    showAppSnack(context, error ?? 'الكود مش صح', isError: true);
    _code.clear();
    setState(() {});
  }

  Future<void> _resend() async {
    final phone = ref.read(authControllerProvider).pendingPhone ?? '';
    await ref.read(authControllerProvider.notifier).sendCode(phone);
    if (!mounted) return;
    showAppSnack(context, 'بعتنالك كود جديد');
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final phone = auth.pendingPhone ?? '';

    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'اكتب كود التحقق',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'بعتنالك ٤ أرقام على ${Formatters.digits(phone)}',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 32),
            Stack(
              children: [
                Row(
                  children: [
                    for (var index = 0; index < 4; index++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: _CodeBox(
                            digit: index < _code.text.length
                                ? _code.text[index]
                                : '',
                            active: index == _code.text.length,
                          ),
                        ),
                      ),
                  ],
                ),
                Positioned.fill(
                  child: TextField(
                    controller: _code,
                    autofocus: true,
                    showCursor: false,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    style: const TextStyle(color: Colors.transparent),
                    cursorColor: Colors.transparent,
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: Colors.transparent,
                    ),
                    onChanged: (value) {
                      setState(() {});
                      if (value.length == 4) _verify();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            PrimaryButton(
              label: 'تأكيد الكود',
              loading: _verifying,
              onPressed: _code.text.length == 4 ? _verify : null,
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _resend,
                child: const Text('إعادة إرسال الكود'),
              ),
            ),
            const Spacer(),
            const Center(
              child: Text(
                'الكود بيوصلك في رسالة SMS',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({required this.digit, required this.active});

  final String digit;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active ? AppColors.primary : AppColors.line,
          width: active ? 1.6 : 1,
        ),
      ),
      child: Text(
        Formatters.digits(digit),
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
