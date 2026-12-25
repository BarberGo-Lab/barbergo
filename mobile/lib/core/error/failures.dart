/// فئة أساسية موحدة لجميع الأخطاء في طبقة Domain (Pure Dart — بدون استيراد Flutter).
sealed class Failure {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'Failure(code: $code, message: $message)';
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'تعذّر الاتصال بالخادم حالياً، يرجى المحاولة لاحقاً.',
    String? code,
  ]) : super(code: code);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'لا يوجد اتصال بالإنترنت، تحقق من الشبكة وحاول مجدداً.',
  ]) : super(code: 'network_offline');
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'تعذّر قراءة البيانات المحفوظة محلياً.'])
      : super(code: 'cache_error');
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'فشل التحقق من الهوية أو انتهت الجلسة.'])
      : super(code: 'auth_error');
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'ليس لديك صلاحية تنفيذ هذا الإجراء.'])
      : super(code: 'unauthorized');
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message) : super(code: 'validation_error');
}

class ConflictFailure extends Failure {
  const ConflictFailure([
    super.message = 'تم حجز هذا الموعد للتو، يرجى اختيار توقيت بديل.',
  ]) : super(code: 'slot_conflict');
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'العنصر المطلوب غير موجود.'])
      : super(code: 'not_found');
}
