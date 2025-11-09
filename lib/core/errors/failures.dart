import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'Terjadi kesalahan pada server'])
      : super(message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(
    [String message = 'Tidak ada koneksi internet. Periksa koneksi Anda'],
  ) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Gagal mengambil data lokal'])
      : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Data tidak valid'])
      : super(message);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([String message = 'Akses tidak diizinkan'])
      : super(message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'Data tidak ditemukan'])
      : super(message);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([String message = 'Koneksi timeout. Silakan coba lagi'])
      : super(message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([String message = 'Terjadi kesalahan tidak terduga'])
      : super(message);
}

// Helper function to map error messages to failures
Failure mapExceptionToFailure(dynamic exception) {
  if (exception is ServerException) {
    return ServerFailure(exception.message);
  } else if (exception is NetworkException) {
    return NetworkFailure(exception.message);
  } else if (exception is CacheException) {
    return CacheFailure(exception.message);
  } else if (exception is ValidationException) {
    return ValidationFailure(exception.message);
  } else if (exception is UnauthorizedException) {
    return UnauthorizedFailure(exception.message);
  } else if (exception is NotFoundException) {
    return NotFoundFailure(exception.message);
  } else if (exception is TimeoutException) {
    return TimeoutFailure(exception.message);
  }
  return UnknownFailure(exception.toString());
}
