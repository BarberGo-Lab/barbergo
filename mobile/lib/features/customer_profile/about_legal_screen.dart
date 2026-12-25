import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/widgets/mock_artwork.dart';

class AboutLegalScreen extends StatelessWidget {
  const AboutLegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('عن التطبيق والسياسات'),
          bottom: const TabBar(
            tabs: <Tab>[
              Tab(text: 'عن التطبيق'),
              Tab(text: 'الشروط'),
              Tab(text: 'الخصوصية'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            ListView(
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                const Center(child: BarberBrandLogo(size: 80, showWordmark: true)),
                const SizedBox(height: 16),
                Text(
                  'BarberGo هي منصة ذكية لاكتشاف وحجز صالونات الحلاقة تجمع بين البحث الجغرافي والتقييمات الموثّقة وتخصيص القصة (Style Brief) والتتبع اللحظي للطابور.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                const Card(
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        title: Text('الإصدار'),
                        trailing: Text(AppConfig.appVersion),
                      ),
                      Divider(),
                      ListTile(
                        title: Text('الوضع الحالي'),
                        trailing: Text('معاينة تفاعلية (Mock)'),
                      ),
                      Divider(),
                      ListTile(
                        title: Text('الدعم'),
                        trailing: Text('support@barbergo.eg'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: const <Widget>[
                Text(
                  'شروط الاستخدام\n\n'
                  '1. الإلغاء المجاني متاح قبل الموعد بساعتين على الأقل.\n\n'
                  '2. تكرار عدم الحضور (No-Show) 3 مرات يقيّد الحجز الفوري لحماية أوقات الحلاقين.\n\n'
                  '3. تُقيَّد التقييمات بالحجوزات المكتملة فقط ولمرة واحدة لكل حجز خلال 7 أيام.\n\n'
                  '4. في حال انتهاء اشتراك الصالون يختفي من البحث الجديد مع بقاء الحجوزات المؤكدة مسبقاً قابلة للإتمام.',
                  style: TextStyle(height: 1.7),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: const <Widget>[
                Text(
                  'سياسة الخصوصية\n\n'
                  '1. تُستخدم بيانات الموقع الجغرافي فقط لحساب المسافة وترتيب أقرب الصالونات.\n\n'
                  '2. الصور المرجعية المرفوعة في (Style Brief) تُضغط على الجهاز (≤ 500 KB) ولا يطلع عليها سوى الحلاق المختار.\n\n'
                  '3. يتم تطبيق قواعد صلاحيات صارمة (RLS) لمنع أي مستخدم من الوصول لبيانات أو حجوزات غيره.\n\n'
                  '4. في نسخة المعاينة الحالية تُحفظ جميع البيانات محلياً في الذاكرة فقط وتُمسح عند إعادة التشغيل.',
                  style: TextStyle(height: 1.7),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
