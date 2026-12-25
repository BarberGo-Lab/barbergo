import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    this.phone = '01012345678',
    this.flow = 'login',
  });

  final String phone;
  final String flow; // login | register | reset

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _digits =
      List<TextEditingController>.generate(4, (_) => TextEditingController());
  final List<FocusNode> _nodes = List<FocusNode>.generate(4, (_) => FocusNode());
  int _secondsLeft = 45;
  Timer? _timer;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final TextEditingController c in _digits) {
      c.dispose();
    }
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _digits.map((TextEditingController c) => c.text).join();

  void _verify() {
    final store = AppStoreScope.read(context);
    if (_code.length < 4) {
      setState(() => _error = 'أدخل الأرقام الأربعة كاملة.');
      return;
    }
    if (!store.verifyOtp(_code)) {
      setState(
        () => _error =
            'رمز التحقق غير صحيح! استخدم الرمز التجريبي ${AppConfig.demoOtpCode}.',
      );
      return;
    }
    setState(() => _error = null);
    showAppSnackBar(context, 'تم التحقق بنجاح!', isSuccess: true);
    if (widget.flow == 'reset') {
      Navigator.of(context).pushReplacementNamed(AppRoutes.resetPassword);
    } else if (widget.flow == 'register') {
      Navigator.of(context).pushReplacementNamed(AppRoutes.completeProfile);
    } else {
      if (store.currentRole == UserRole.customer && !store.locationGranted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.locationPermission,
          (_) => false,
        );
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.homeRouteForRole(store.currentRole),
          (_) => false,
        );
      }
    }
  }

  void _fillDemo() {
    for (int i = 0; i < 4; i++) {
      _digits[i].text = AppConfig.demoOtpCode[i];
    }
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('التحقق برمز OTP')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 12),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.sms_outlined,
                  size: 34,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 18),
              Text('أدخل رمز التحقق', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'تم إرسال رمز مكوّن من 4 أرقام إلى الرقم ${widget.phone}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List<Widget>.generate(4, (int i) {
                    return Container(
                      width: 60,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      child: TextField(
                        controller: _digits[i],
                        focusNode: _nodes[i],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          errorText: _error != null ? '' : null,
                          errorStyle: const TextStyle(height: 0, fontSize: 0),
                        ),
                        onChanged: (String v) {
                          if (_error != null) setState(() => _error = null);
                          if (v.isNotEmpty && i < 3) {
                            _nodes[i + 1].requestFocus();
                          } else if (v.isEmpty && i > 0) {
                            _nodes[i - 1].requestFocus();
                          }
                        },
                      ),
                    );
                  }),
                ),
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              PrimaryButton(label: 'تأكيد الرمز', onPressed: _verify),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _fillDemo,
                icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: const Text('تعبئة الرمز التجريبي (${AppConfig.demoOtpCode})'),
              ),
              const SizedBox(height: 12),
              if (_secondsLeft > 0)
                Text(
                  'إعادة إرسال الرمز بعد ${AppFormatters.countdown(_secondsLeft)}',
                  style: theme.textTheme.bodySmall,
                )
              else
                TextButton(
                  onPressed: () {
                    _startTimer();
                    showAppSnackBar(
                      context,
                      'تمت إعادة إرسال رمز التحقق (1234).',
                      isSuccess: true,
                    );
                  },
                  child: const Text('إعادة إرسال الرمز'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
