import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/book.dart';
import '../repositories/book_repository.dart';

class GetBookDetails implements UseCase<Book, GetBookDetailsParams> {
  final BookRepository repository;

  GetBookDetails(this.repository);

  @override
  Future<Either<Failure, Book>> call(GetBookDetailsParams params) async {
    return await repository.getBookDetails(params.key);
  }
}

class GetBookDetailsParams extends Equatable {
  final String key;

  const GetBookDetailsParams({required this.key});

  @override
  List<Object> get props => [key];
}
