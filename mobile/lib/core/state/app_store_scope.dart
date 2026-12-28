import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../mock/mock_app_store.dart';

/// موفّر خفيف الوزن لـ [MockAppStore] مبني على [InheritedNotifier] دون حزم إضافية.
class AppStoreScope extends InheritedNotifier<MockAppStore> {
  const AppStoreScope({
    super.key,
    required MockAppStore store,
    required super.child,
  }) : super(notifier: store);

  /// يشترك في التحديثات لإعادة بناء الودجت عند تغيّر الحالة.
  static MockAppStore of(BuildContext context) {
    final AppStoreScope? scope =
        context.dependOnInheritedWidgetOfExactType<AppStoreScope>();
    assert(scope != null && scope.notifier != null, 'AppStoreScope غير موجود في الشجرة.');
    return scope!.notifier!;
  }

  /// يقرأ المتجر دون الاشتراك في التحديثات (مناسب داخل callbacks).
  static MockAppStore read(BuildContext context) {
    final AppStoreScope? scope =
        context.getInheritedWidgetOfExactType<AppStoreScope>();
    assert(scope != null && scope.notifier != null, 'AppStoreScope غير موجود في الشجرة.');
    return scope!.notifier!;
  }
}
