sealed class NetworkException implements Exception {
  const NetworkException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NoInternetException extends NetworkException {
  const NoInternetException() : super('اتصال اینترنت برقرار نیست.');
}

class ServerException extends NetworkException {
  const ServerException([super.message = 'خطا در دریافت اطلاعات از سرور.']);
}

class NotFoundException extends NetworkException {
  const NotFoundException() : super('فیلم یا سریال مورد نظر پیدا نشد.');
}

class ServiceUnavailableException extends NetworkException {
  const ServiceUnavailableException()
      : super('سرویس اطلاعاتی در دسترس نیست. لطفاً بعداً تلاش کنید.');
}

class InvalidApiKeyException extends NetworkException {
  const InvalidApiKeyException()
      : super('کلید API نامعتبر است یا دسترسی رد شد (401).');
}
