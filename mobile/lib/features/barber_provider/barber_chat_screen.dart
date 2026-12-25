import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/widgets/shared_chat_view.dart';
import '../../mock/models/app_models.dart';

class BarberChatScreen extends StatelessWidget {
  const BarberChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppUser customer = AppStoreScope.of(context).customer;
    return SharedChatView(
      viewerRole: UserRole.barber,
      peerName: customer.name,
      peerSubtitle: 'عميل • حجز #BG-2041',
      peerPalette: customer.paletteIndex,
      quickReplies: const <String>[
        'في انتظارك على الموعد!',
        'دورك بعد 10 دقائق تقريباً',
        'اطلعت على الصورة المرجعية وممتازة',
        'اعتذر عن تأخير 15 دقيقة',
      ],
    );
  }
}
