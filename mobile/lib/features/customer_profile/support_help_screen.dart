import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class SupportHelpScreen extends StatefulWidget {
  const SupportHelpScreen({super.key});

  @override
  State<SupportHelpScreen> createState() => _SupportHelpScreenState();
}

class _SupportHelpScreenState extends State<SupportHelpScreen> {
  final TextEditingController _subjectCtrl = TextEditingController();
  final TextEditingController _msgCtrl = TextEditingController();
  String _salonName = 'جنتلمان لاونج — مدينة نصر';

  static const List<(String, String)> _faqs = <(String, String)>[
    (
      'كيف يعمل متتبع الطابور الحي (Live Queue)؟',
      'بعد تسجيل وصولك للصالون أو مسح رمز QR، يعرض التطبيق رقمك في الدور وعدد العملاء قبلك والوقت المتوقع للبدء مع تحديث فوري عند أي تأخير.',
    ),
    (
      'ما هي سياسة الإلغاء وعدم الحضور (No-Show)؟',
      'الإلغاء مجاني حتى ساعتين قبل الموعد. تكرار عدم الحضور 3 مرات دون إلغاء يؤدي لتقييد الحجز الفوري مؤقتاً.',
    ),
    (
      'ماذا يعني قفل الموعد لمدة 5 دقائق (HOLD)؟',
      'عند اختيار وقت معين، نحجزه لك مؤقتاً لمدة 5 دقائق حتى تكمل إضافة الصورة المرجعية والدفع دون أن يحجزه شخص آخر.',
    ),
    (
      'هل يمكنني تقييم الصالون والحلاق بشكل منفصل؟',
      'نعم! بعد اكتمال الحجز، يُفتح التقييم الموثّق لمدة 7 أيام لمرة واحدة فقط مع نجوم منفصلة للصالون وأخرى للحلاق.',
    ),
  ];

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<String> salonNames =
        store.allSalons.map((Salon s) => s.name).toList();
    if (!salonNames.contains(_salonName) && salonNames.isNotEmpty) {
      _salonName = salonNames.first;
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الدعم الفني والشكاوى'),
          bottom: const TabBar(
            tabs: <Tab>[
              Tab(text: 'الأسئلة الشائعة'),
              Tab(text: 'تقديم شكوى'),
              Tab(text: 'تذاكري'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _faqs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, int i) => Card(
                child: ExpansionTile(
                  shape: const Border(),
                  title: Text(
                    _faqs[i].$1,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Text(
                        _faqs[i].$2,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text(
                  'أرسل شكوى أو مقترحاً (ستظهر مباشرة في لوحة مدير المنصة للمعاينة)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _salonName,
                  decoration: const InputDecoration(labelText: 'الصالون المعني'),
                  items: salonNames
                      .map((String n) => DropdownMenuItem<String>(
                            value: n,
                            child: Text(n, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (String? v) {
                    if (v != null) setState(() => _salonName = v);
                  },
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _subjectCtrl,
                  label: 'عنوان الشكوى',
                  hint: 'مثال: تأخر عن الموعد المحدد',
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _msgCtrl,
                  label: 'تفاصيل المشكلة',
                  maxLines: 4,
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'إرسال التذكرة',
                  goldAccent: true,
                  onPressed: () {
                    if (_subjectCtrl.text.trim().isEmpty ||
                        _msgCtrl.text.trim().isEmpty) {
                      showAppSnackBar(
                        context,
                        'يرجى إدخال عنوان وتفاصيل الشكوى.',
                        isError: true,
                      );
                      return;
                    }
                    store.submitComplaint(
                      subject: _subjectCtrl.text,
                      message: _msgCtrl.text,
                      salonName: _salonName,
                    );
                    _subjectCtrl.clear();
                    _msgCtrl.clear();
                    showAppSnackBar(
                      context,
                      'تم إرسال الشكوى بنجاح وظهرت لدى الإدارة.',
                      isSuccess: true,
                    );
                  },
                ),
              ],
            ),
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: store.complaints.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, int i) {
                final ComplaintTicket c = store.complaints[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(c.subject,
                                  style: Theme.of(context).textTheme.titleSmall),
                            ),
                            StatusPill(
                              label: c.status.labelAr,
                              color: c.status.color,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${c.salonName} • ${AppFormatters.relativeTime(c.createdAt)}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(c.message,
                            style: Theme.of(context).textTheme.bodySmall),
                        if (c.resolutionNote != null) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            'الرد: ${c.resolutionNote}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
