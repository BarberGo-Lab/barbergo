import 'package:material_ui/material_ui.dart';

import '../../mock/models/app_models.dart';
import '../state/app_store_scope.dart';
import '../theme/app_colors.dart';
import 'app_buttons_and_inputs.dart';

enum SkeletonKind { list, grid, detail }

/// غلاف ذكي يدعم الحالات الأربع الإلزامية من التحليل (Loading / Empty / Error / Offline)
/// ويتفاعل لحظياً مع مبدّل الحالة العالمي في أداة المعاينة.
class StateViewWrapper extends StatelessWidget {
  const StateViewWrapper({
    super.key,
    required this.child,
    this.isEmpty = false,
    this.emptyTitle = 'لا توجد عناصر حالياً',
    this.emptySubtitle = 'جرّب تعديل خيارات البحث أو أضف عنصراً جديداً.',
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.skeletonKind = SkeletonKind.list,
    this.onRetry,
    this.respectGlobalState = true,
  });

  final Widget child;
  final bool isEmpty;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final SkeletonKind skeletonKind;
  final VoidCallback? onRetry;
  final bool respectGlobalState;

  @override
  Widget build(BuildContext context) {
    final UiPreviewState global = respectGlobalState
        ? AppStoreScope.of(context).previewState
        : UiPreviewState.normal;

    switch (global) {
      case UiPreviewState.loading:
        return ShimmerLoadingSkeleton(kind: skeletonKind);
      case UiPreviewState.empty:
        return AppEmptyState(
          icon: emptyIcon,
          title: emptyTitle,
          subtitle: emptySubtitle,
          actionLabel: emptyActionLabel ?? 'العودة للوضع العادي',
          onAction: () {
            AppStoreScope.read(context).setPreviewState(UiPreviewState.normal);
            onEmptyAction?.call();
          },
        );
      case UiPreviewState.error:
        return AppErrorState(
          onRetry: () {
            AppStoreScope.read(context).setPreviewState(UiPreviewState.normal);
            onRetry?.call();
          },
        );
      case UiPreviewState.offline:
        return AppOfflineState(
          onRetry: () {
            AppStoreScope.read(context).setPreviewState(UiPreviewState.normal);
            onRetry?.call();
          },
        );
      case UiPreviewState.normal:
        if (isEmpty) {
          return AppEmptyState(
            icon: emptyIcon,
            title: emptyTitle,
            subtitle: emptySubtitle,
            actionLabel: emptyActionLabel,
            onAction: onEmptyAction,
          );
        }
        return child;
    }
  }
}

class ShimmerLoadingSkeleton extends StatefulWidget {
  const ShimmerLoadingSkeleton({
    super.key,
    this.kind = SkeletonKind.list,
  });

  final SkeletonKind kind;

  @override
  State<ShimmerLoadingSkeleton> createState() => _ShimmerLoadingSkeletonState();
}

class _ShimmerLoadingSkeletonState extends State<ShimmerLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color base =
        isDark ? AppColors.darkSurfaceVariant : const Color(0xFFE7E3D8);
    final Color hi =
        isDark ? const Color(0xFF3A3F4B) : const Color(0xFFF5F3EC);

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double slide = _controller.value * 2 - 1;
        final BoxDecoration box = BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment(slide - 1, -0.2),
            end: Alignment(slide + 1, 0.2),
            colors: <Color>[base, hi, base],
          ),
        );

        Widget bar(double h, [double? w]) =>
            Container(height: h, width: w, decoration: box);

        if (widget.kind == SkeletonKind.grid) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: 6,
            itemBuilder: (_, _) => bar(200),
          );
        }

        if (widget.kind == SkeletonKind.detail) {
          return ListView(
            padding: const EdgeInsets.all(16),
            physics: const NeverScrollableScrollPhysics(),
            children: <Widget>[
              bar(190),
              const SizedBox(height: 16),
              bar(24, 210),
              const SizedBox(height: 10),
              bar(16, 140),
              const SizedBox(height: 20),
              bar(84),
              const SizedBox(height: 12),
              bar(84),
              const SizedBox(height: 12),
              bar(52),
            ],
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (_, _) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: Row(
              children: <Widget>[
                bar(76, 86),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      bar(16),
                      const SizedBox(height: 8),
                      bar(12, 130),
                      const SizedBox(height: 10),
                      bar(12, 90),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: AppColors.gold),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: 20),
              PrimaryButton(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    this.title = 'حدث خطأ غير متوقع',
    this.subtitle = 'تعذّر تحميل البيانات حالياً. تأكد من المحاولة مرة أخرى.',
    required this.onRetry,
  });

  final String title;
  final String subtitle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.error_outline_rounded,
      title: title,
      subtitle: subtitle,
      actionLabel: 'إعادة المحاولة',
      onAction: onRetry,
    );
  }
}

class AppOfflineState extends StatelessWidget {
  const AppOfflineState({
    super.key,
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.wifi_off_rounded,
      title: 'لا يوجد اتصال بالإنترنت',
      subtitle: 'أنت تتصفح حالياً في وضع عدم الاتصال. تحقق من الشبكة وأعد المحاولة.',
      actionLabel: 'إعادة المحاولة',
      onAction: onRetry,
    );
  }
}
