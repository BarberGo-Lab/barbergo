import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../mock/mock_app_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined,
                      color: AppColors.gold),
                  title: const Text('الوضع الداكن (Dark Theme)'),
                  subtitle: const Text('فحمي داكن مع لمسات ذهبية'),
                  value: store.isDarkMode,
                  onChanged: (_) => store.toggleTheme(),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.language_rounded,
                      color: AppColors.gold),
                  title: const Text('لغة التطبيق'),
                  subtitle: Text(store.selectedLanguage),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    final String next = store.selectedLanguage == 'العربية (مصر)'
                        ? 'English (قريباً)'
                        : 'العربية (مصر)';
                    store.setLanguage(next);
                    showAppSnackBar(
                      context,
                      'تم اختيار $next (الواجهة عربية RTL في نسخة المعاينة).',
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  title: const Text('إشعارات تأكيد الحجز والتذكير'),
                  subtitle: const Text('تذكير قبل الموعد بـ 30 دقيقة'),
                  value: store.notifyBookings,
                  onChanged: (bool v) =>
                      store.updateNotificationPrefs(bookings: v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('تنبيهات الطابور الحي والتأخير'),
                  subtitle: const Text('تنبيه "اقترب دورك" وتحديث +15 دقيقة'),
                  value: store.notifyQueue,
                  onChanged: (bool v) => store.updateNotificationPrefs(queue: v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('العروض وكوبونات الخصم'),
                  value: store.notifyOffers,
                  onChanged: (bool v) =>
                      store.updateNotificationPrefs(offers: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SecondaryButton(
            label: 'حذف الحساب (محاكاة)',
            icon: Icons.delete_forever_outlined,
            color: AppColors.error,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (BuildContext ctx) => AlertDialog(
                title: const Text('تأكيد حذف الحساب'),
                content: const Text(
                  'هل أنت متأكد؟ هذه عملية محاكاة فقط ولن يتم حذف أي بيانات حقيقية.',
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('إلغاء'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      showAppSnackBar(
                        context,
                        'تم إرسال طلب حذف الحساب (محاكاة).',
                      );
                    },
                    child: const Text('تأكيد'),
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
