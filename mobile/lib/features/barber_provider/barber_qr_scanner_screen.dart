import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class BarberQrScannerScreen extends StatefulWidget {
  const BarberQrScannerScreen({super.key});

  @override
  State<BarberQrScannerScreen> createState() => _BarberQrScannerScreenState();
}

class _BarberQrScannerScreenState extends State<BarberQrScannerScreen> {
  final TextEditingController _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  void _checkInByCode(String raw) {
    final MockAppStore store = AppStoreScope.read(context);
    final String code = raw.trim().toUpperCase();
    final Booking? found = store.allBookings.cast<Booking?>().firstWhere(
          (Booking? b) => b?.code.toUpperCase() == code,
          orElse: () => null,
        );
    if (found == null) {
      showAppSnackBar(
        context,
        'لم يتم العثور على تذكرة بالكود $code (جرّب BG-2041).',
        isError: true,
      );
      return;
    }
    store.updateBookingStatus(found.id, BookingStatus.checkedIn);
    showAppSnackBar(
      context,
      'تم مسح التذكرة #${found.code} وتسجيل وصول ${found.customerName}!',
      isSuccess: true,
    );
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.barberBookingDetails,
      arguments: found.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.charcoal,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: Colors.white,
        title: const Text('مسح تذكرة العميل (QR)'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 10),
              const Text(
                'وجّه الكاميرا نحو رمز QR الخاص بالعميل (محاكاة بدون Camera SDK)',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 28),
              const MockQrScannerFrame(size: 230),
              const SizedBox(height: 28),
              PrimaryButton(
                label: 'محاكاة مسح تذكرة صالحة (#BG-2041)',
                icon: Icons.qr_code_2_rounded,
                goldAccent: true,
                onPressed: () => _checkInByCode('BG-2041'),
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _codeCtrl,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'أو أدخل الكود يدوياً (BG-2048)',
                        hintStyle: const TextStyle(color: Colors.white38),
                        fillColor: AppColors.charcoalSoft,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: AppColors.darkBorder),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _checkInByCode(_codeCtrl.text),
                    child: const Text('تحقق'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
