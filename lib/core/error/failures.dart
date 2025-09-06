import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure();

  @override
  List<Object> get props => [];
}

class ServerFailure extends Failure {
  const ServerFailure();
}

class ConnectionFailure extends Failure {
  const ConnectionFailure();
}

class CacheFailure extends Failure {
  const CacheFailure();
}
