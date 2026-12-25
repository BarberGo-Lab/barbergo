import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../routing/app_routes.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const List<_SlideData> _slides = <_SlideData>[
    _SlideData(
      title: 'اكتشف أقرب الصالونات الموثّقة',
      subtitle:
          'تصفّح صالونات القاهرة بالقائمة أو الخريطة، وقارن الأسعار والتقييمات الموثّقة وأوقات الانتظار الفورية.',
      icon: Icons.map_outlined,
      badge: '1 / 3 • اكتشاف ذكي',
      paletteIndex: 0,
    ),
    _SlideData(
      title: 'خصّص قصّتك قبل ما توصل',
      subtitle:
          'اختر ستايل جاهز من كتالوج القصات أو أرفق صورة مرجعية مع ملاحظاتك ليجهّزها الحلاق بدقة دون عناء الوصف.',
      icon: Icons.style_outlined,
      badge: '2 / 3 • Style Brief',
      paletteIndex: 2,
    ),
    _SlideData(
      title: 'تابع دورك لحظياً بدون انتظار',
      subtitle:
          'احصل على تذكرة QR الرقمية، راقب موقعك في الطابور الحي، واستلم تنبيهاً فورياً عند اقتراب دورك أو أي تحديث.',
      icon: Icons.notifications_active_outlined,
      badge: '3 / 3 • تتبع حي',
      paletteIndex: 6,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_index < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.roleSelection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: <Widget>[
                  const BarberBrandLogo(size: 38),
                  const SizedBox(width: 10),
                  Text('BarberGo', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context)
                        .pushReplacementNamed(AppRoutes.roleSelection),
                    child: const Text('تخطي'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (int i) => setState(() => _index = i),
                itemBuilder: (BuildContext context, int i) {
                  final _SlideData slide = _slides[i];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Column(
                      children: <Widget>[
                        MockVisualBanner(
                          paletteIndex: slide.paletteIndex,
                          icon: slide.icon,
                          iconSize: 64,
                          height: 280,
                          borderRadius: BorderRadius.circular(28),
                          topStartBadge: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              slide.badge,
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(_slides.length, (int i) {
                      final bool active = i == _index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.gold
                              : theme.colorScheme.outline,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: _index == _slides.length - 1 ? 'ابدأ الآن' : 'التالي',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _goNext,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context)
                        .pushReplacementNamed(AppRoutes.login),
                    child: const Text('لديك حساب بالفعل؟ سجّل الدخول'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badge,
    required this.paletteIndex,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String badge;
  final int paletteIndex;
}
