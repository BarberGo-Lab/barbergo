import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/widgets/shared_chat_view.dart';
import '../../mock/models/app_models.dart';

class CustomerChatScreen extends StatelessWidget {
  const CustomerChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Barber barber = AppStoreScope.of(context).activeBarber;
    return SharedChatView(
      viewerRole: UserRole.customer,
      peerName: barber.name,
      peerSubtitle: barber.isAvailable ? 'متاح الآن • جنتلمان لاونج' : 'مشغول مؤقتاً',
      peerPalette: barber.paletteIndex,
      quickReplies: const <String>[
        'هل الموعد في وقته؟',
        'أنا في الطريق الآن',
        'وصلت الصالون',
        'هل يمكن إضافة تحديد لحية؟',
      ],
    );
  }
}
