import 'package:material_ui/material_ui.dart';

import '../core/state/app_store_scope.dart';
import '../core/theme/app_colors.dart';
import '../mock/models/app_models.dart';
import '../routing/app_routes.dart';

/// مراقب مسارات خفيف لإخفاء الزر العائم أثناء فتح شاشة فهرس الشاشات.
class UiExplorerRouteObserver extends NavigatorObserver {
  UiExplorerRouteObserver(this.isOnExplorer);
  final ValueNotifier<bool> isOnExplorer;

  void _sync(Route<dynamic>? route) {
    final bool onExplorer = route?.settings.name == AppRoutes.uiExplorer;
    if (isOnExplorer.value != onExplorer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        isOnExplorer.value = onExplorer;
      });
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _sync(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _sync(previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _sync(newRoute);
}

/// زر عائم قابل للسحب يظهر فوق جميع الشاشات عند تفعيل `kEnableUiExplorer`.
class UiExplorerOverlay extends StatefulWidget {
  const UiExplorerOverlay({
    super.key,
    required this.navigatorKey,
    required this.isOnExplorer,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final ValueNotifier<bool> isOnExplorer;
  final Widget child;

  @override
  State<UiExplorerOverlay> createState() => _UiExplorerOverlayState();
}

class _UiExplorerOverlayState extends State<UiExplorerOverlay> {
  Offset? _position;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    const double btnWidth = 138;
    const double btnHeight = 40;
    final double minX = 8;
    final double maxX = (size.width - btnWidth - 8).clamp(minX, double.infinity);
    final double minY = padding.top + 8;
    final double maxY =
        (size.height - padding.bottom - btnHeight - 76).clamp(minY, double.infinity);

    final Offset current = _position ?? Offset(maxX, maxY - 12);
    final double left = current.dx.clamp(minX, maxX);
    final double top = current.dy.clamp(minY, maxY);
    final UiPreviewState state = AppStoreScope.of(context).previewState;

    return Stack(
      children: <Widget>[
        widget.child,
        ValueListenableBuilder<bool>(
          valueListenable: widget.isOnExplorer,
          builder: (BuildContext context, bool hidden, _) {
            if (hidden) return const SizedBox.shrink();
            return Positioned(
              left: left,
              top: top,
              child: GestureDetector(
                onPanUpdate: (DragUpdateDetails details) {
                  setState(() {
                    _position = Offset(
                      (left + details.delta.dx).clamp(minX, maxX),
                      (top + details.delta.dy).clamp(minY, maxY),
                    );
                  });
                },
                onTap: () {
                  widget.navigatorKey.currentState
                      ?.pushNamed(AppRoutes.uiExplorer);
                },
                child: Material(
                  color: AppColors.charcoal.withValues(alpha: 0.92),
                  elevation: 8,
                  shadowColor: Colors.black54,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: state == UiPreviewState.normal
                          ? AppColors.gold
                          : AppColors.warning,
                      width: 1.4,
                    ),
                  ),
                  child: SizedBox(
                    width: btnWidth,
                    height: btnHeight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            state == UiPreviewState.normal
                                ? Icons.grid_view_rounded
                                : state.icon,
                            size: 16,
                            color: state == UiPreviewState.normal
                                ? AppColors.gold
                                : AppColors.warning,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              state == UiPreviewState.normal
                                  ? 'معاينة الشاشات'
                                  : 'حالة: ${state.labelAr}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
