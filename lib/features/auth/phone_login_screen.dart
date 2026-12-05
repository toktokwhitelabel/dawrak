import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_snack.dart';
import '../../core/widgets/primary_button.dart';
import '../../demo/demo_driver.dart';
import '../../state/providers.dart';
import 'otp_screen.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final TextEditingController _phone = TextEditingController();

  @override
  void initState() {
    super.initState();
    DemoDriver.instance.bindAll({
      'login.fill': _fillDemoPhone,
      'login.submit': _submit,
    });
  }

  @override
  void dispose() {
    DemoDriver.instance.unbindAll(['login.fill', 'login.submit']);
    _phone.dispose();
    super.dispose();
  }

  void _fillDemoPhone() {
    setState(() => _phone.text = '01001234567');
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final controller = ref.read(authControllerProvider.notifier);
    await controller.sendCode(_phone.text);
    if (!mounted) return;

    final state = ref.read(authControllerProvider);
    if (state.error != null) {
      showAppSnack(context, state.error!, isError: true);
      return;
    }
    if (state.verificationId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const OtpScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final config = ref.watch(appConfigProvider);

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.primarySoft, Color(0x00E3F0EC)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [AppColors.primary, AppColors.primaryDark],
                      ),
                    ),
                    child: const Icon(
                      Icons.content_cut_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'أهلاً بيك في دورك',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'سجّل برقم الموبايل، شوف مين قدامك في الصالون، واحجز دورك بضغطة.',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.muted,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 34),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                    maxLength: 11,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: AppColors.ink,
                    ),
                    decoration: const InputDecoration(
                      hintText: '01012345678',
                      counterText: '',
                      prefixIcon: Icon(Icons.phone_iphone_rounded, size: 20),
                    ),
                  ),
                  if (auth.error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      auth.error!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'ابعت كود التحقق',
                    loading: auth.busy,
                    onPressed: _phone.text.length >= 11 ? _submit : null,
                  ),
                  if (config.demoMode) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.science_outlined,
                            size: 18,
                            color: AppColors.ink,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'وضع العرض: كود التحقق ١٢٣٤',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  const Text(
                    'بالدخول أنت موافق على شروط الاستخدام وسياسة الخصوصية.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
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
