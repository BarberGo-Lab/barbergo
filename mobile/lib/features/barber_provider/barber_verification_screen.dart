import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class BarberVerificationScreen extends StatelessWidget {
  const BarberVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('توثيق المستندات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'ارفع مستنداتك للحصول على شارة "حلاق موثّق" وزيادة ظهورك في نتائج البحث (محاكاة رفع ملف بدون صلاحيات نظام).',
              style: TextStyle(fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 14),
          for (final VerificationDoc doc in store.verificationDocs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(doc.title,
                                style: theme.textTheme.titleSmall),
                          ),
                          const SizedBox(width: 8),
                          StatusPill(
                            label: doc.status.labelAr,
                            color: doc.status.color,
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(doc.subtitle, style: theme.textTheme.bodySmall),
                      if (doc.fileName != null) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          'الملف المرفق: ${doc.fileName}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                      if (doc.status != VerificationDocStatus.verified) ...<Widget>[
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: doc.fileName == null
                              ? 'رفع ملف (محاكاة)'
                              : 'استبدال الملف (محاكاة)',
                          icon: Icons.upload_file_rounded,
                          onPressed: () {
                            store.uploadVerificationDoc(
                              doc.id,
                              'uploaded_${doc.id}.pdf',
                            );
                            showAppSnackBar(
                              context,
                              'تم رفع "${doc.title}" وإرساله للمراجعة.',
                              isSuccess: true,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
