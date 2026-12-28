
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons_and_inputs.dart';
import '../../../../routing/app_routes.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();

  bool _obscure = true;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  double get _strength {
    final String v = _passCtrl.text;

    if (v.isEmpty) return 0;
    if (v.length < 6) return 0.3;
    if (v.length < 9) return 0.65;

    return 1.0;
  }

  void _updatePassword() {
    if (_passCtrl.text.length < 6) {
      showAppSnackBar(
        context,
        'كلمة المرور يجب أن تكون 6 أحرف على الأقل.',
        isError: true,
      );
      return;
    }

    if (_passCtrl.text != _confirmCtrl.text) {
      showAppSnackBar(
        context,
        'كلمتا المرور غير متطابقتين.',
        isError: true,
      );
      return;
    }

    context.read<AuthBloc>().add(
          AuthPasswordUpdateRequested(
            password: _passCtrl.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final Color barColor = _strength >= 0.9
        ? AppColors.success
        : (_strength >= 0.6
            ? AppColors.warning
            : AppColors.error);

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.passwordUpdated) {
          showAppSnackBar(
            context,
            'تم تحديث كلمة المرور بنجاح!',
            isSuccess: true,
          );

          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.login,
            (_) => false,
          );
        } else if (state.status == AuthStatus.error) {
          showAppSnackBar(
            context,
            state.message ?? 'تعذر تحديث كلمة المرور.',
            isError: true,
          );
        }
      },
      builder: (context, state) {
        final bool isLoading = state.status == AuthStatus.loading;

        return Scaffold(
          appBar: AppBar(
            title: const Text('إعادة تعيين كلمة المرور'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                Text(
                  'اختر كلمة مرور جديدة',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'يفضّل أن تحتوي على 8 أحرف على الأقل وأرقام.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _passCtrl,
                  label: 'كلمة المرور الجديدة',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscure,
                  onChanged: (_) => setState(() {}),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscure = !_obscure);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: _strength,
                    minHeight: 5,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(barColor),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirmCtrl,
                  label: 'تأكيد كلمة المرور',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscure,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: isLoading
                      ? 'جارٍ تحديث كلمة المرور...'
                      : 'حفظ كلمة المرور',
                  onPressed: isLoading ? null : _updatePassword,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
