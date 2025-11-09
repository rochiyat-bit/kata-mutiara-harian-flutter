import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../repositories/quote_repository.dart';

@lazySingleton
class RegisterFCMToken {
  final QuoteRepository repository;

  RegisterFCMToken(this.repository);

  Future<Either<Failure, void>> call(FCMParams params) async {
    return await repository.registerFCMToken(
      token: params.token,
      deviceId: params.deviceId,
    );
  }
}

class FCMParams extends Equatable {
  final String token;
  final String deviceId;

  const FCMParams({
    required this.token,
    required this.deviceId,
  });

  @override
  List<Object> get props => [token, deviceId];
}
